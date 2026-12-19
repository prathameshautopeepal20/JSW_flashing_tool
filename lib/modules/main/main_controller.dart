// Logic ported from Simpson SiDia PFS
// (lib/views/screens/psf_homeScreen/controllers/psf_home_screen_controller.dart).
// Same dongle connect, List No lookup, isolate flash, DTC and PID calls.
// Removed for this demo: ESN, PLC, IGN, harness/continuity, IQA, CAN frames, reports.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ap_dongle_comm/utils/comm_controller_isolate_safe.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../dongle/connectionWifiService.dart';
import '../../dongle/getJson_service.dart';
import '../../dongle/pfs_isolate_flash.dart';
import '../../modals/all.models.dart' as all_ds;
import '../../modals/listNumber.model.dart' as list_ds;
import '../../modals/pidDataset.model.dart' as pid_ds;
import '../../routes/app_pages.dart';
import '../../modals/listNumber.model.dart' as list_ds;
import 'flash_lane.dart';
import 'package:get_storage/get_storage.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const GetMaterialApp());
}


String _decodeLatin1Isolate(Uint8List bytes) => latin1.decode(bytes);

class _IdentifiedEcu {
  _IdentifiedEcu({
    required this.ecuEntry,
    required this.variantCode,
    required this.modelName,
    required this.subModelName,
    required this.flashFileUrl,
    required this.datasetType,
  });
  final all_ds.SubmodelModelecu ecuEntry;
  final String? variantCode;
  final String? modelName;
  final String? subModelName;
  final String flashFileUrl;
  final String? datasetType;
}

class MainController extends GetxController {
  final ApiService _api = ApiService();
  final ConnectionWifi _connectionWifi = ConnectionWifi();
  static const int _dongleFlashPort = AppConstants.donglePort;

  final List<FlashLane> lanes = [];
  final selectedLane = 0.obs;
  late final String username;

  FlashLane get current => lanes[selectedLane.value];

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    username = arg is String && arg.isNotEmpty ? arg : AppConstants.loginId;
    for (var i = 0; i < AppConstants.dongleIps.length; i++) {
      final lane = FlashLane(laneNumber: i + 1, ip: AppConstants.dongleIps[i]);
      lane.logActivity('Lane ready - dongle ${lane.ip}:$_dongleFlashPort');
      lanes.add(lane);
    }
    unawaited(_connectAllDongles());
  }

  @override
  void onClose() {
    _dongleStatusTimer?.cancel();
    for (final t in _socketRetryTimers.values) {
      t.cancel();
    }
    for (final lane in lanes) {
      lane.stopPidLoop = true;
      lane.dispose();
    }
    for (final comm in _laneCommControllers.values) {
      unawaited(comm.disconnect().catchError((_) {}));
    }
    super.onClose();
  }

  void selectLane(int index) => selectedLane.value = index;

  // Top bar counters
  int get onlineCount => lanes.where((l) => l.dongleConnected.value || l.isFlashing.value).length;
  int get flashingCount => lanes.where((l) => l.isFlashing.value).length;

  // ═════════════════════════ Dongle connect (from PFS) ═════════════════════════

  final Map<int, Completer<void>?> _connectInFlight = {};
  final Map<int, CommControllerIsolateSafe> _laneCommControllers = {};
  final Map<int, Timer> _socketRetryTimers = {};

  /// All dongles connect to their sockets at startup.
  Future<void> _connectAllDongles() async {
    _startDongleStatusMonitor();
    for (int i = 0; i < lanes.length; i++) {
      await connectDongleSocketForLane(i);
    }
  }

  /// Connects the dongle socket. If an ECU is known (after List No),
  /// the ECU protocol / TX / RX headers are applied too.
  Future<void> connectDongleForLane(int laneIndex) async {
    await connectDongleSocketForLane(laneIndex);
    await _applyEcuSettingsIfConnected(laneIndex);
  }

  Future<void> _applyEcuSettingsIfConnected(int laneIndex) async {
    final lane = lanes[laneIndex];
    final ecu = lane.matchedEcu?.ecu;
    final dll = lane.dllFunctions;
    if (!lane.dongleConnected.value || dll == null || ecu == null) return;
    if (lane.isFlashing.value || lane.isDongleBusy) return;
    try {
      await dll.setDongleProperties(
        ecu.protocol?.name ?? '',
        ecu.protocol?.autopeepal ?? '',
        ecu.txHeader ?? '',
        ecu.rxHeader ?? '',
      );
      lane.logActivity('Dongle configured for ${ecu.name} '
          '(${ecu.protocol?.name}, TX ${ecu.txHeader}, RX ${ecu.rxHeader})');
    } catch (e) {
      lane.logActivity('Could not apply ECU settings: $e', LogLevel.error);
    }
  }

  /// Connects only the dongle socket (no ECU needed). The lane then shows Idle.
  Future<void> connectDongleSocketForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (lane.dongleConnected.value && lane.dllFunctions != null) return;
    if (lane.isFlashing.value) return;

    final existing = _connectInFlight[laneIndex];
    if (existing != null) {
      await existing.future;
      return;
    }
    final completer = Completer<void>();
    _connectInFlight[laneIndex] = completer;

    try {
      lane.dongleConnecting.value = true;
      lane.dongleError.value = '';

      // Channel from the ECU when known, otherwise channel 0.
      final channelParts = lane.matchedEcu?.ecu?.channel?.split('-');
      final channelId =
          (channelParts != null && channelParts.length > 1) ? '0${channelParts[1]}' : '00';

      final connected = await _connectionWifi.connectDongleForLane(
        lane.ip,
        channelId: channelId,
        port: _dongleFlashPort,
      );
      if (connected == null) {
        lane.dongleConnected.value = false;
        lane.dongleError.value = 'Failed to connect to dongle at ${lane.ip}.';
        _scheduleSocketRetry(laneIndex);
        return;
      }

      lane.dllFunctions = connected.dll;
      _laneCommControllers[laneIndex] = connected.comm;
      lane.dongleConnected.value = true;
      _socketRetryTimers[laneIndex]?.cancel();
      lane.firmwareVersion.value = await connected.dll.getFirmware();
      lane.logActivity(
          'Dongle connected - MAC ${connected.macId}, firmware ${lane.firmwareVersion.value}',
          LogLevel.success);
    } catch (e) {
      lane.dongleConnected.value = false;
      lane.dllFunctions = null;
      lane.dongleError.value = e.toString().replaceFirst('Exception: ', '');
      _scheduleSocketRetry(laneIndex);
    } finally {
      lane.dongleConnecting.value = false;
      _connectInFlight.remove(laneIndex);
      completer.complete();
      _updateDongleStatus(laneIndex);
    }
  }

  void _scheduleSocketRetry(int laneIndex) {
    _socketRetryTimers[laneIndex]?.cancel();
    _socketRetryTimers[laneIndex] = Timer(const Duration(seconds: 10), () async {
      final lane = lanes[laneIndex];
      if (lane.dongleConnected.value || lane.isFlashing.value) return;
      await connectDongleForLane(laneIndex);
      if (!lane.dongleConnected.value) _scheduleSocketRetry(laneIndex);
    });
  }

  /// Tap on a lane's dot in the top bar.
  Future<void> reconnectDongleWithFeedback(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (_laneIsBusy(laneIndex)) return;
    lane.logActivity('Reconnecting dongle ${lane.ip} ...');
    await releaseDongleForLane(laneIndex);
    await connectDongleForLane(laneIndex);
    if (!lane.dongleConnected.value) {
      lane.logActivity('Dongle ${lane.ip} did not answer', LogLevel.error);
    }
  }

  Future<void> releaseDongleForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    lane.dongleConnected.value = false;
    lane.dllFunctions = null;
    final comm = _laneCommControllers.remove(laneIndex);
    if (comm == null) return;
    try {
      await comm.disconnect();
    } catch (e) {
      debugPrint('[Lane ${lane.laneNumber}] disconnect error: $e');
    }
  }

  // ───────── Dongle status: Offline (red) / Idle (yellow) / Online (green) ─────────
  Timer? _dongleStatusTimer;
  int _statusTick = 0;
  bool _dongleCheckRunning = false;
  final Map<int, int> _aliveFails = {};

  void _markEcuReply(int laneIndex) {
    lanes[laneIndex].lastEcuReply = DateTime.now();
    _updateDongleStatus(laneIndex);
  }

  void _updateDongleStatus(int laneIndex) {
    if (laneIndex < 0 || laneIndex >= lanes.length) return;
    final lane = lanes[laneIndex];
    String status;
    if (lane.isFlashing.value) {
      status = 'online'; // flashing = talking to the ECU
    } else if (lane.isReconnectingAfterFlash.value) {
      status = 'idle'; // dongle restarting after the flash
    } else if (!lane.dongleConnected.value) {
      status = 'offline';
    } else {
      final last = lane.lastEcuReply;
      final talking = last != null && DateTime.now().difference(last) < const Duration(seconds: 10);
      final busy = lane.pidPlaying.value || lane.dtcRefreshing.value || lane.dtcClearing.value;
      status = (talking || busy) ? 'online' : 'idle';
    }
    if (lane.dongleStatus.value != status) lane.dongleStatus.value = status;
  }

  bool _laneIsBusy(int i) {
    final lane = lanes[i];
    return lane.isFlashing.value ||
        lane.isDongleBusy ||
        lane.dongleConnecting.value ||
        lane.isReconnectingAfterFlash.value ||
        lane.pidPlaying.value ||
        lane.dtcRefreshing.value ||
        lane.dtcClearing.value;
  }

  /// Dongle-only check (firmware version). It does not talk to the ECU.
  Future<bool> _dongleAlive(FlashLane lane) async {
    final dll = lane.dllFunctions;
    if (dll == null) return false;
    try {
      final resp = await dll.mDongleComm.getFirmwareVersion().timeout(const Duration(seconds: 3));
      return resp != null && resp.length >= 6;
    } catch (_) {
      return false;
    }
  }

  void _startDongleStatusMonitor() {
    _dongleStatusTimer?.cancel();
    _dongleStatusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _statusTick++;
      for (int i = 0; i < lanes.length; i++) {
        _updateDongleStatus(i);
      }
      if (_statusTick % 3 == 0) unawaited(_checkDonglesAlive());
    });
  }

  /// Every 3 s: a dongle that stopped answering is shown Offline and
  /// reconnected in the background. Two failed checks in a row are needed.
  Future<void> _checkDonglesAlive() async {
    if (_dongleCheckRunning) return;
    _dongleCheckRunning = true;
    try {
      for (int i = 0; i < lanes.length; i++) {
        final lane = lanes[i];
        if (!lane.dongleConnected.value || lane.dllFunctions == null) {
          await _tryReconnect(i);
          continue;
        }
        if (_laneIsBusy(i)) continue;

        lane.isDongleBusy = true;
        bool alive;
        try {
          alive = await _dongleAlive(lane);
        } finally {
          lane.isDongleBusy = false;
        }

        if (alive) {
          _aliveFails[i] = 0;
          continue;
        }
        _aliveFails[i] = (_aliveFails[i] ?? 0) + 1;
        if (_aliveFails[i]! >= 2 && lane.dongleConnected.value) {
          lane.logActivity('Dongle is not responding - Offline', LogLevel.error);
          await releaseDongleForLane(i);
          _aliveFails[i] = 0;
          _updateDongleStatus(i);
          _scheduleSocketRetry(i);
        }
      }
    } finally {
      _dongleCheckRunning = false;
    }
  }

  /// The dongle is offline. When its port answers again, connect it again.
  Future<void> _tryReconnect(int i) async {
    final lane = lanes[i];
    if (lane.isFlashing.value || lane.dongleConnecting.value || lane.isReconnectingAfterFlash.value) {
      return;
    }
    if (!await _isDonglePortReachable(lane.ip, _dongleFlashPort)) return;
    lane.logActivity('Dongle is back - connecting the socket...');
    await connectDongleForLane(i);
  }

  Future<bool> _isDonglePortReachable(String ip, int port) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 800));
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _waitForDongleReady(String ip, int port, Duration maxWait) async {
    final deadline = DateTime.now().add(maxWait);
    while (DateTime.now().isBefore(deadline)) {
      if (await _isDonglePortReachable(ip, port)) return true;
      await Future.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  // ═════════════════════════ List No (from PFS) ═════════════════════════

  all_ds.AllModel? _modelsCache;
  list_ds.ListNumber? _variantListCache;

  Future<all_ds.AllModel> _ensureModels() async {
    return _modelsCache ??= await _api.getModels();
  }

  Future<list_ds.ListNumber> _ensureVariantList({bool forceRefresh = false}) async {
    if (!forceRefresh && _variantListCache != null) return _variantListCache!;
    return _variantListCache = await _api.getVariantsList();
  }


    /// GET variant/list/?variant_code=<List No>
  /// One call gives everything: ECU protocol, TX/RX headers, DTC/PID dataset ids,
  /// seed-key algo, flash config (sequence file, checksum) and the flash file.
  Future<_IdentifiedEcu> identifyFromListNumber(String scanned) async {
    final code = scanned.trim();
    final data = await _api.getVariantByCode(code);
    final results = (data['results'] as List?)?.whereType<Map>().toList() ?? [];
    if (results.isEmpty) throw Exception('List Number "$code" not found.');

    // Exact variant_code match first, otherwise the first result.
    var variant = Map<String, dynamic>.from(results.first);
    for (final r in results) {
      if ((r['variant_code'] ?? '').toString().toUpperCase() == code.toUpperCase()) {
        variant = Map<String, dynamic>.from(r);
        break;
      }
    }

    final subModel = variant['sub_model'] is Map
        ? Map<String, dynamic>.from(variant['sub_model'] as Map)
        : <String, dynamic>{};

    // ECU: lowest priority number first
    final ecus = ((subModel['ecus'] as List?) ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (ecus.isEmpty) throw Exception('No ECU configured for List Number "$code".');
    ecus.sort((a, b) => ((a['priority'] as num?) ?? 99).compareTo((b['priority'] as num?) ?? 99));
    final ecuJson = ecus.first;

    // Flash config of that ECU (sequence file, checksum type, ecu map file, files)
    final flashCfgs = ((ecuJson['ecu'] as List?) ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (flashCfgs.isEmpty) {
      throw Exception('No flash configuration for ECU "${ecuJson['name']}".');
    }
    final flashCfg = flashCfgs.first;

    List<all_ds.Dataset> datasets(String key) => ((ecuJson[key] as List?) ?? [])
        .whereType<Map>()
        .map((x) => all_ds.Dataset.fromJson(Map<String, dynamic>.from(x)))
        .toList();

    final ecuEntry = all_ds.SubmodelModelecu(
      id: ecuJson['id'] as int?,
      ecu: all_ds.Ecu.fromJson(ecuJson),
      datasets: datasets('datasets'),
      pidDatasets: datasets('pid_datasets'),
      flashFile: all_ds.FlashFile.fromJson(flashCfg),
    );

    // Flash file: variant_ecu production SW (latest first) -> first file in the flash config
    String? flashFileUrl;
    String? datasetType;
    final ecuId = ecuJson['id'];
    final variantEcus = ((variant['variant_ecu'] as List?) ?? [])
        .whereType<Map>()
        .where((v) => v['ecu'] is Map && (v['ecu'] as Map)['id'] == ecuId && v['is_active'] != false)
        .toList()
      ..sort((a, b) => (b['is_latest'] == true ? 1 : 0) - (a['is_latest'] == true ? 1 : 0));
    for (final v in variantEcus) {
      final sw = v['production_sw_id'];
      final url = sw is Map ? sw['data_file']?.toString() : null;
      if (url != null && url.isNotEmpty) {
        flashFileUrl = url;
        datasetType = 'Production SW';
        break;
      }
    }
    if (flashFileUrl == null) {
      final files = ((flashCfg['file'] as List?) ?? []).whereType<Map>().toList();
      final url = files.isNotEmpty ? files.first['data_file']?.toString() : null;
      if (url != null && url.isNotEmpty) {
        flashFileUrl = url;
        datasetType = 'ECU flash file';
      }
    }
    if (flashFileUrl == null) throw Exception('No flash file found for List Number "$code".');

    return _IdentifiedEcu(
      ecuEntry: ecuEntry,
      variantCode: variant['variant_code']?.toString(),
      modelName: variant['vehicle_model']?.toString(),
      subModelName: subModel['name']?.toString(),
      flashFileUrl: flashFileUrl,
      datasetType: datasetType,
    );
  }

  Future<void> onScanListNumberForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    var scanned = lane.listNumberController.text.trim();

    // Scanned label: 21.10.2026/3293/2026/82.5/0/CPCB4+/  ->  List No = 3293
    if (scanned.contains('/')) {
      final parts = scanned.split('/');
      final parsed = parts.length > 1 ? parts[1].trim() : '';
      if (parsed.isNotEmpty) {
        scanned = parsed;
        lane.listNumberController.text = parsed;
      }
    }

    if (scanned.isEmpty) {
      lane.listNumberError.value = 'Enter List Number';
      return;
    }
    if (lane.isLookingUpListNumber.value || _laneIsBusy(laneIndex)) return;
    // if (!ApiSession.hasToken) {
    //   lane.listNumberError.value =
    //       'No server token. Set apiUsername / apiPassword in app_constants.dart and log in again.';
    //   return;
    // }

    lane.isLookingUpListNumber.value = true;
    lane.listNumberError.value = '';
    lane.logActivity('List Number scanned: $scanned');

    try {
      final result = await identifyFromListNumber(scanned);
      _applyLane(laneIndex, result, scanned);
      unawaited(connectDongleForLane(laneIndex)); // applies protocol / TX / RX
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      lane.listNumberError.value = message;
      lane.logActivity('List Number failed: $message', LogLevel.error);
    } finally {
      lane.isLookingUpListNumber.value = false;
    }
  }

  Future<_IdentifiedEcu> identifyFromListNumberFromCatalog(String scanned) async {
    String leadingToken(String raw) {
      final match = RegExp(r'^[A-Za-z0-9.]+').firstMatch(raw.trim());
      return (match?.group(0) ?? raw.trim()).toUpperCase();
    }

    final token = leadingToken(scanned);

    var list = await _ensureVariantList();
    var variant = (list.results ?? [])
        .firstWhereOrNull((r) => leadingToken(r.variantCode ?? '') == token);
    if (variant == null) {
      list = await _ensureVariantList(forceRefresh: true);
      variant = (list.results ?? [])
          .firstWhereOrNull((r) => leadingToken(r.variantCode ?? '') == token);
    }
    if (variant == null) throw Exception('List Number "$scanned" not found.');

    final vehicleModelId = variant.vehicleModel;
    final subModelId = variant.subModel;
    if (vehicleModelId == null || subModelId == null) {
      throw Exception('This List Number has no vehicle model/sub-model.');
    }

    final allModel = await _ensureModels();
    all_ds.Result? matchedModel;
    all_ds.SubModel? matchedSubModel;
    for (final result in allModel.results ?? <all_ds.Result>[]) {
      if (result.id != vehicleModelId) continue;
      matchedModel = result;
      matchedSubModel = (result.subModels ?? <all_ds.SubModel>[])
          .firstWhereOrNull((s) => s.id == subModelId);
      break;
    }
    if (matchedModel == null || matchedSubModel == null) {
      throw Exception('No matching model/sub-model found in catalog.');
    }

    final ecuList = matchedSubModel.submodelModelecu ?? <all_ds.SubmodelModelecu>[];
    final ecuEntry = ecuList.firstOrNull;
    if (ecuEntry == null) throw Exception('No ECU configuration found for this List Number.');
    final resolvedEcuId = ecuEntry.ecu?.id;

    // Flash file: D dataset (latest) -> T dataset (latest) -> variant ECU file.
    String? flashFileUrl;
    String? datasetType;
    final dMatches = (variant.dDatasetEcu ?? []).where((e) => e.ecu == resolvedEcuId).toList();
    final dFile = (dMatches.firstWhereOrNull((e) => e.isLatest == true) ?? dMatches.firstOrNull)?.dataFile;
    if (dFile != null && dFile.isNotEmpty) {
      flashFileUrl = dFile;
      datasetType = 'D Dataset';
    }
    if (flashFileUrl == null) {
      final tMatches = (variant.tDatasetEcu ?? []).where((e) => e.ecu == resolvedEcuId).toList();
      final tFile = (tMatches.firstWhereOrNull((e) => e.isLatest == true) ?? tMatches.firstOrNull)?.dataFile;
      if (tFile != null && tFile.isNotEmpty) {
        flashFileUrl = tFile;
        datasetType = 'T Dataset';
      }
    }
    if (flashFileUrl == null) {
      final vFile = (variant.variantEcu ?? [])
          .firstWhereOrNull((e) => e.ecu == resolvedEcuId)
          ?.dataFile
          ?.dataFile;
      if (vFile != null && vFile.isNotEmpty) {
        flashFileUrl = vFile;
        datasetType = 'Variant file';
      }
    }
    if (flashFileUrl == null) {
      throw Exception('No flash file found for List Number "$scanned".');
    }

    return _IdentifiedEcu(
      ecuEntry: ecuEntry,
      variantCode: variant.variantCode,
      modelName: matchedModel.name,
      subModelName: matchedSubModel.name,
      flashFileUrl: flashFileUrl,
      datasetType: datasetType,
    );
  }

  void _applyLane(int laneIndex, _IdentifiedEcu identified, String listNo) {
    final lane = lanes[laneIndex];
    final ecuEntry = identified.ecuEntry;
    lane.clearJob();
    lane.matchedEcu = ecuEntry;
    lane.displayListNo.value = identified.variantCode ?? listNo;
    lane.displayModelName.value = identified.modelName ?? '-';
    lane.displaySubModelName.value = identified.subModelName ?? '-';
    lane.ecuName.value = ecuEntry.ecu?.name ?? '-';
    lane.datasetType.value = identified.datasetType ?? '-';
    lane.resolvedFlashFileUrl.value = identified.flashFileUrl;
    lane.resolvedFlashFileName.value = identified.flashFileUrl.split('/').last;
    lane.dtcDatasetId = ecuEntry.datasets?.firstOrNull?.id;
    lane.pidDatasetId = ecuEntry.pidDatasets?.firstOrNull?.id;
    lane.logActivity(
        'Loaded ${lane.displayModelName.value} / ${lane.displaySubModelName.value} - '
        'ECU ${lane.ecuName.value} - ${lane.resolvedFlashFileName.value}',
        LogLevel.success);
  }

  void resetLane(int laneIndex) {
    final lane = lanes[laneIndex];
    if (lane.isFlashing.value || lane.isReconnectingAfterFlash.value) return;
    lane.stopPidLoop = true;
    lane.pidPlaying.value = false;
    lane.clearJob();
    lane.listNumberController.clear();
    lane.listNumberError.value = '';
    lane.logActivity('Lane reset - ready for the next ECU');
  }

  // ═════════════════════════ Flash (from PFS) ═════════════════════════

  final _sharedHttpClient = HttpClient()
    ..maxConnectionsPerHost = 8
    ..connectionTimeout = const Duration(seconds: 15)
    ..badCertificateCallback = (cert, host, port) => true; // same bypass as Simpson

  Future<String> _downloadAsRawStringFast(String url) async {
    final request = await _sharedHttpClient.getUrl(Uri.parse(url));
    final response = await request.close();
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    if (response.statusCode != 200) {
      throw Exception('Download failed (${response.statusCode})');
    }
    return compute(_decodeLatin1Isolate, bytes);
  }

  List<all_ds.EcuMapFile> _parseEcuMapFilesFromSequence(String sequenceContent) {
    final result = <all_ds.EcuMapFile>[];
    for (final rawLine in sequenceContent.split('\n')) {
      final line = rawLine.replaceAll('\r', '').trim();
      if (!line.startsWith('EcuMapFile')) continue;
      final colonIdx = line.indexOf(':');
      if (colonIdx == -1) continue;
      final info = line.substring(colonIdx + 1);
      String? startAddress;
      String? endAddress;
      for (final item in info.split('+')) {
        final trimmed = item.trim();
        if (!trimmed.startsWith('<')) continue;
        final endIdx = trimmed.indexOf('>');
        if (endIdx == -1) continue;
        final values = trimmed.substring(1, endIdx).split(',');
        if (values.length < 2) continue;
        final reference = values[0].trim();
        final value = values[1].trim();
        if (reference.contains('start_address')) {
          startAddress = value;
        } else if (reference.contains('end_address')) {
          endAddress = value;
        }
      }
      if (startAddress != null && endAddress != null) {
        result.add(all_ds.EcuMapFile(
          startAddress: startAddress,
          startAddr: int.tryParse(startAddress, radix: 16),
          endAddress: endAddress,
          endAddr: int.tryParse(endAddress, radix: 16),
        ));
      }
    }
    return result;
  }

  Future<String> _readJson(List<all_ds.EcuMapFile> ecuMapFiles, String checksumAlgo, Uint8List hexBytes) async {
    try {
      return await compute(
        convertHexToJsonIsolate,
        HexToJsonArgs(streamBytes: hexBytes, ecuMapFiles: ecuMapFiles, checksumAlgo: checksumAlgo),
      );
    } catch (e) {
      return '';
    }
  }

  Future<void> onStartFlash(int index) async {
    final lane = lanes[index];
    if (lane.isFlashing.value) return;
    if (!lane.hasJob) {
      _toast('Flash', 'Enter a List Number first to resolve the flash file.');
      return;
    }
    if (!lane.dongleConnected.value || lane.dllFunctions == null) {
      _toast('Flash', 'The dongle for Lane ${lane.laneNumber} is not connected.');
      return;
    }
    if (lane.isDongleBusy || lane.pidPlaying.value) {
      _toast('Flash', 'This lane\'s dongle is busy - stop Live PID / wait for DTC first.');
      return;
    }

    lane.isDongleBusy = true;
    lane.clearResults();
    lane.isFlashing.value = true;
    lane.flashStatus.value = 'Flashing Started';
    lane.flashStopwatch?.cancel();
    lane.flashStopwatch = Timer.periodic(const Duration(seconds: 1), (_) => lane.flashElapsedSeconds.value++);
    lane.logActivity('Flashing started - ${lane.ecuName.value}');

    String? result;
    final dllBefore = lane.dllFunctions;
    var dongleReleased = false;
    try {
      final ecuEntry = lane.matchedEcu!;
      final flashConfig = ecuEntry.flashFile;
      if (flashConfig == null || (flashConfig.sequenceFile ?? '').isEmpty) {
        throw Exception('Flash file configuration missing');
      }

      lane.flashStatus.value = 'Downloading Dataset...';
      lane.logActivity('Downloading sequence file + flash file...');
      final results = await Future.wait([
        _downloadAsRawStringFast(flashConfig.sequenceFile!),
        _downloadAsRawStringFast(lane.resolvedFlashFileUrl.value!),
      ]);
      final sequenceContent = results[0];
      final hexContent = results[1];

      var ecuMapFiles = flashConfig.ecuMapFile ?? <all_ds.EcuMapFile>[];
      if (ecuMapFiles.isEmpty) ecuMapFiles = _parseEcuMapFilesFromSequence(sequenceContent);
      if (ecuMapFiles.isEmpty) throw Exception('ECU MAP FILE missing - cannot generate flash JSON.');

      lane.flashStatus.value = 'Preparing flash data...';
      final flashJson = await _readJson(
        ecuMapFiles,
        flashConfig.flashCheckSumType?.toString() ?? '',
        Uint8List.fromList(hexContent.codeUnits),
      );
      if (flashJson.isEmpty) throw Exception('Flash JSON generation failed');

      // Hand the dongle over to the flash isolate (it opens its own socket).
              await releaseDongleForLane(index);
        dongleReleased = true;
        await Future.delayed(const Duration(seconds: 2));
        // Do not start the flash until the dongle's port answers again.
        final flashIp = lane.ip;
        if (flashIp != null && flashIp.isNotEmpty) {
          lane.logActivity('Waiting for the dongle before flashing...');
          await _waitForDongleReady(
              flashIp, _dongleFlashPort, const Duration(seconds: 40));
        }

      lane.flashStatus.value = 'Flashing ECU...';
      lane.logActivity('Flashing ECU on its own isolate...');
      result = await _runFlashInIsolate(
        laneNumber: lane.laneNumber,
        host: lane.ip,
        port: _dongleFlashPort,
        protocolName: ecuEntry.ecu?.protocol?.name ?? '',
        protocolHex: ecuEntry.ecu?.protocol?.autopeepal ?? '',
        txHeader: ecuEntry.ecu?.txHeader ?? '',
        rxHeader: ecuEntry.ecu?.rxHeader ?? '',
        flashJson: flashJson,
        interpreter: sequenceContent,
        seedKeyAlgo: ecuEntry.ecu?.seedkeyalgoFnIndex?.value ?? '',
        onProgress: (percent) => lane.flashProgress.value = percent.clamp(0.0, 1.0).toDouble(),
      );
    } catch (e) {
      result = e.toString().replaceFirst('Exception: ', '');
    }

    lane.flashStopwatch?.cancel();
    lane.isFlashing.value = false;
    _trySendProceedSignals();

    // ---------- Failed ----------
    if (result == null || result.isEmpty || result != 'NOERROR') {
      lane.flashFailed.value = true;
      lane.flashStatus.value = 'Flash Failed: $result';
      lane.logActivity('FLASH FAILED: $result (${lane.formattedElapsed})', LogLevel.error);
      if (!dongleReleased) {
        // Failed before the hand-over: the old connection is still alive.
        lane.dllFunctions = dllBefore;
        lane.dongleConnected.value = dllBefore != null;
        lane.isDongleBusy = false;
      } else {
        lane.isDongleBusy = false;
        unawaited(_reconnectAfterFlash(index));
      }
      return;
    }

    // ---------- Passed ----------
    lane.flashProgress.value = 1;
    lane.flashPassed.value = true;
    lane.flashStatus.value = 'Flash Completed';
    lane.logActivity('FLASH PASSED in ${lane.formattedElapsed}', LogLevel.success);
    lane.isDongleBusy = false;
    await _reconnectAfterFlash(index);

    // Ready for Read DTC / Run PID: load the descriptions + PID list now.
    unawaited(loadDtcForLane(index));
    unawaited(loadPidForLane(index));
  }

  /// After the flash isolate closed its socket: wait for the dongle port
  /// and reconnect the normal (main isolate) connection.
  Future<void> _reconnectAfterFlash(int index) async {
    final lane = lanes[index];
    lane.isReconnectingAfterFlash.value = true;
    try {
      final teardown = _laneFlashTeardownCompleters[lane.laneNumber];
      if (teardown != null && !teardown.isCompleted) await teardown.future;

      lane.logActivity('Waiting for the dongle to come back...');
      if (!await _waitForDongleReady(lane.ip, _dongleFlashPort, const Duration(minutes: 5))) {
        lane.logActivity('Dongle port not reachable after 5 minutes', LogLevel.error);
      }
      final deadline = DateTime.now().add(const Duration(minutes: 5));
      var attempt = 0;
      while (DateTime.now().isBefore(deadline)) {
        attempt++;
        await connectDongleForLane(index);
        if (lane.dongleConnected.value && lane.dllFunctions != null) break;
        await Future.delayed(Duration(seconds: attempt <= 10 ? 1 : 3));
      }
      if (lane.dongleConnected.value) {
        lane.logActivity('Dongle reconnected after flash', LogLevel.success);
      } else {
        lane.logActivity('Dongle did not reconnect - tap its dot to retry (may need power-cycle)',
            LogLevel.error);
      }
    } finally {
      lane.isReconnectingAfterFlash.value = false;
    }
  }

  // ---- Isolate flash (same as PFS _runFlashInIsolate) ----
  final Set<String> _activeFlashProtocols = {};
  final Map<int, SendPort> _pendingLaneCloseSignal = {};
  final Map<int, Completer<void>> _laneFlashTeardownCompleters = {};

  void _trySendProceedSignals() {
    if (_pendingLaneCloseSignal.isEmpty) return;
    final ready = <int>[];
    for (final laneNum in _pendingLaneCloseSignal.keys) {
      final lane = lanes.firstWhereOrNull((l) => l.laneNumber == laneNum);
      if (lane == null || lane.isFlashing.value) continue;
      ready.add(laneNum);
    }
    for (final laneNum in ready) {
      _pendingLaneCloseSignal.remove(laneNum)?.send('proceed');
    }
  }

  Future<String?> _runFlashInIsolate({
    required int laneNumber,
    required String host,
    required int port,
    required String protocolName,
    required String protocolHex,
    required String txHeader,
    required String rxHeader,
    required String flashJson,
    required String interpreter,
    required String seedKeyAlgo,
    required void Function(double percent) onProgress,
  }) async {
    // Same-protocol lanes flash in parallel; a different protocol waits.
    final signature = '$protocolHex|$txHeader|$rxHeader';
    while (_activeFlashProtocols.isNotEmpty && !_activeFlashProtocols.contains(signature)) {
      await Future.delayed(const Duration(seconds: 1));
    }
    _activeFlashProtocols.add(signature);

    final receivePort = ReceivePort();
    Isolate? isolate;
    final completer = Completer<String?>();
    final teardownCompleter = Completer<void>();
    _laneFlashTeardownCompleters[laneNumber] = teardownCompleter;

    final sub = receivePort.listen((message) {
      if (message is! PfsFlashMessage) return;
      switch (message.type) {
        case 'progress':
          if (message.percent != null) onProgress(message.percent!);
          break;
        case 'controlPort':
          if (message.controlPort != null) {
            _pendingLaneCloseSignal[laneNumber] = message.controlPort!;
            _trySendProceedSignals();
          }
          break;
        case 'done':
          if (!completer.isCompleted) completer.complete(message.result);
          break;
        case 'error':
          if (!completer.isCompleted) completer.complete(message.result ?? 'ERROR');
          break;
        case 'closed':
          if (!teardownCompleter.isCompleted) teardownCompleter.complete();
          break;
      }
    });

    try {
      final args = PfsFlashArgs(
        host: host,
        port: port,
        protocolName: protocolName,
        protocolHex: protocolHex,
        txHeader: txHeader,
        rxHeader: rxHeader,
        flashJson: flashJson,
        interpreter: interpreter,
        seedKeyAlgo: seedKeyAlgo,
        laneNumber: laneNumber,
      );
      final errorPort = ReceivePort();
      isolate = await Isolate.spawn(
        pfsFlashIsolateEntry,
        [receivePort.sendPort, args],
        onError: errorPort.sendPort,
        errorsAreFatal: false,
      );
      errorPort.listen((error) {
        if (!completer.isCompleted) completer.complete('ISOLATE_CRASHED: $error');
        errorPort.close();
      });
      return await completer.future;
    } catch (e) {
      if (!teardownCompleter.isCompleted) teardownCompleter.complete();
      return e.toString();
    } finally {
      final isolateRef = isolate;
      unawaited(() async {
        try {
          await teardownCompleter.future.timeout(const Duration(minutes: 10));
        } catch (_) {
          if (!teardownCompleter.isCompleted) teardownCompleter.complete();
        }
        await sub.cancel();
        receivePort.close();
        isolateRef?.kill(priority: Isolate.beforeNextEvent);
        _activeFlashProtocols.remove(signature);
        _pendingLaneCloseSignal.remove(laneNumber);
        _laneFlashTeardownCompleters.remove(laneNumber);
      }());
    }
  }

  // ═════════════════════════ DTC (from PFS) ═════════════════════════

  Future<void> loadDtcForLane(int index) async {
    final lane = lanes[index];
    final id = lane.dtcDatasetId;
    if (id == null) return;
    try {
      final result = await _api.getDtcDataset(id: id);
      lane.dtcCodes
        ..clear()
        ..addAll((result.results ?? []).expand((item) => item.dtcCode ?? []));
    } catch (e) {
      lane.logActivity('DTC dataset not loaded: ${e.toString().replaceFirst('Exception: ', '')}',
          LogLevel.error);
    }
  }

  Future<void> readLiveDtcForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (lane.dtcRefreshing.value || lane.isFlashing.value || lane.pidPlaying.value) return;
    lane.dtcRefreshing.value = true;
    lane.logActivity('DTC read - reading the DTCs from the ECU...');
    try {
      final ok = await _readLiveDtcCore(laneIndex);
      lane.logActivity(
          ok
              ? 'DTC read finished - ${lane.dtcReadResults.length} code(s)'
              : 'DTC read failed - ${lane.dtcError.value}',
          ok ? (lane.dtcReadResults.isEmpty ? LogLevel.success : LogLevel.error) : LogLevel.error);
    } finally {
      lane.dtcRefreshing.value = false;
    }
  }

  Future<bool> _readLiveDtcCore(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (lane.dllFunctions == null || lane.matchedEcu == null) {
      lane.dtcError.value = 'Connect the dongle for this lane first.';
      return false;
    }
    final ecu = lane.matchedEcu!.ecu;
    if (ecu?.readDtcFnIndex?.value == null) {
      lane.dtcError.value = 'No DTC read function configured for this ECU.';
      return false;
    }

    lane.dtcError.value = '';
    lane.isDongleBusy = true;
    try {
      if (lane.dtcCodes.isEmpty) await loadDtcForLane(laneIndex);

      await lane.dllFunctions!.setDongleProperties(
        ecu?.protocol?.name ?? '',
        ecu?.protocol?.autopeepal ?? '',
        ecu?.txHeader ?? '',
        ecu?.rxHeader ?? '',
      );

      final readResult = await lane.dllFunctions!.readDtc(ecu!.readDtcFnIndex!.value!);
      if (readResult == null) {
        lane.dtcReadResults.clear();
        lane.dtcError.value = 'ECU communication error';
        return false;
      }
      if (readResult.status != 'NO_ERROR') {
        lane.dtcReadResults.clear();
        lane.dtcError.value = readResult.status ?? 'DTC read failed';
        return false;
      }

      final merged = <String, DtcRow>{};
      for (final row in readResult.dtcs ?? <List<String>>[]) {
        if (row.length < 2) continue;
        final code = row[0].toString().toUpperCase();
        final match = lane.dtcCodes.firstWhereOrNull((c) => (c.code ?? '').toUpperCase() == code);
        merged[code] = DtcRow(
          code: code,
          description: match?.description ?? 'Description not found',
          status: row[1].toString(),
        );
      }
      lane.dtcReadResults.assignAll(merged.values.toList());
      lane.dtcRead.value = true;
      _markEcuReply(laneIndex);
      return true;
    } catch (e) {
      lane.dtcError.value = e.toString().replaceFirst('Exception: ', '');
      lane.dtcReadResults.clear();
      return false;
    } finally {
      lane.isDongleBusy = false;
    }
  }

  Future<void> clearDtcForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (lane.dtcClearing.value || lane.isFlashing.value || lane.pidPlaying.value) return;
    if (lane.dllFunctions == null || lane.matchedEcu == null) {
      lane.dtcError.value = 'Connect the dongle for this lane first.';
      return;
    }
    final ecu = lane.matchedEcu!.ecu;
    if (ecu?.clearDtcFnIndex?.value == null) {
      lane.dtcError.value = 'No Clear DTC function configured for this ECU.';
      return;
    }

    lane.dtcClearing.value = true;
    lane.isDongleBusy = true;
    lane.logActivity('Clear DTC - clearing the DTCs on the ECU...');
    var cleared = false;
    try {
      await lane.dllFunctions!.setDongleProperties(
        ecu?.protocol?.name ?? '',
        ecu?.protocol?.autopeepal ?? '',
        ecu?.txHeader ?? '',
        ecu?.rxHeader ?? '',
      );
      final status = await lane.dllFunctions!.clearDtc(ecu!.clearDtcFnIndex!.value!);
      if (status == 'NOERROR') {
        cleared = true;
        lane.logActivity('Clear DTC done - reading again to confirm', LogLevel.success);
      } else {
        lane.dtcError.value = 'Clear DTC failed: ${status ?? 'no response from ECU'}';
        lane.logActivity(lane.dtcError.value, LogLevel.error);
      }
    } catch (e) {
      lane.dtcError.value = e.toString().replaceFirst('Exception: ', '');
      lane.logActivity('Clear DTC failed: ${lane.dtcError.value}', LogLevel.error);
    } finally {
      lane.isDongleBusy = false;
      lane.dtcClearing.value = false;
    }
    if (cleared) await readLiveDtcForLane(laneIndex);
  }

  // ═════════════════════════ PID / live parameters (from PFS) ═════════════════════════

  Future<void> loadPidForLane(int index) async {
    final lane = lanes[index];
    final id = lane.pidDatasetId;
    if (id == null) {
      lane.pidError.value = 'PID dataset not available';
      return;
    }
    try {
      lane.isLoadingPid.value = true;
      lane.pidError.value = '';
      final result = await _api.getPidDataset(id: id);
      final codes = (result.results ?? []).expand<pid_ds.Code>((item) => item.codes ?? []).toList();
      // Same split as PFS applyPidCodes(): IQA codes are not live parameters.
      bool isIqa(pid_ds.Code code) => (code.piCodeVariable ?? const <pid_ds.PiCodeVariables>[])
          .any((v) => v.messageType == pid_ds.MessageType.IQA);
      lane.liveParameterCodes.assignAll(codes.where((c) => !isIqa(c)));
    } catch (e) {
      lane.pidError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      lane.isLoadingPid.value = false;
    }
  }

  /// Run PID / Stop PID. Reads all live parameters again and again until stopped.
  Future<void> togglePidPlaybackForLane(int laneIndex) async {
    final lane = lanes[laneIndex];
    if (lane.pidPlaying.value) {
      lane.stopPidLoop = true;
      lane.pidPlaying.value = false;
      lane.logActivity('Live PID stopped');
      return;
    }
    if (lane.dllFunctions == null) {
      _toast('Live Parameter', 'Connect the dongle for this lane first.');
      return;
    }
    if (lane.liveParameterCodes.isEmpty) await loadPidForLane(laneIndex);
    if (lane.liveParameterCodes.isEmpty) {
      _toast('Live Parameter',
          lane.pidError.value.isEmpty ? 'No parameters available to run.' : lane.pidError.value);
      return;
    }
    if (lane.isDongleBusy || lane.dtcRefreshing.value || lane.dtcClearing.value) {
      _toast('Live Parameter', 'This lane\'s dongle is busy - try again shortly.');
      return;
    }

    lane.stopPidLoop = false;
    lane.pidPlaying.value = true;
    lane.logActivity('Live PID started (${lane.liveParameterCodes.length} parameters)');

    var failures = 0;
    while (!lane.stopPidLoop && !isClosed) {
      lane.isDongleBusy = true;
      final ok = await _readLivePidOnceForLane(laneIndex, lane.liveParameterCodes.toList());
      lane.isDongleBusy = false;
      if (ok) {
        failures = 0;
        _markEcuReply(laneIndex);
      } else if (++failures >= 3) {
        lane.logActivity('Live PID stopped - no response from the ECU', LogLevel.error);
        break;
      }
      await Future.delayed(const Duration(milliseconds: 300));
    }
    lane.pidPlaying.value = false;
  }

  Future<bool> _readLivePidOnceForLane(int laneIndex, List<pid_ds.Code> codes) async {
    final lane = lanes[laneIndex];
    final dll = lane.dllFunctions;
    if (dll == null) return false;
    try {
      final responses = await dll.readPid(codes);
      if (responses == null) return false;
      for (final resp in responses) {
        final code = codes.firstWhereOrNull((c) => c.id == resp.pidId);
        if (code == null) continue;
        for (final variable in code.piCodeVariable ?? <pid_ds.PiCodeVariables>[]) {
          if (variable.id == null) continue;
          if (resp.status == 'NOERROR') {
            final item = resp.variables.firstWhereOrNull((v) => v.pidNumber == variable.id);
            lane.livePidValues[variable.id!] = item?.responseValue ?? 'Not Found';
          } else {
            lane.livePidValues[variable.id!] = resp.status ?? 'ERROR';
          }
        }
      }
      return true;
    } catch (e) {
      lane.logActivity('Live Parameter read error: $e', LogLevel.error);
      return false;
    }
  }

  // ═════════════════════════ Logout ═════════════════════════

  Future<void> logout() async {
    final flashing = lanes.where((l) => l.isFlashing.value).map((l) => l.laneNumber).toList();
    if (flashing.isNotEmpty) {
      _toast('Flashing in progress',
          'Lane ${flashing.join(', ')} is still flashing. Wait for it to finish before logging out.');
      return;
    }
       Get.offAllNamed(AppRoutes.login);
    // Same as Simpson: delete the controller after leaving the page
    // (a short wait so the closing page never uses disposed fields).
    Future.delayed(const Duration(milliseconds: 600), () {
      if (Get.isRegistered<MainController>()) {
        Get.delete<MainController>(force: true);
      }
    });
  }

  void _toast(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.surfaceHigh,
      colorText: AppColors.textPrimary,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }
}
