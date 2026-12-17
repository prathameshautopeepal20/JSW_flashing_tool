import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../dongle/dllFunctions.dart';
import '../../modals/all.models.dart' as all_ds;
import '../../modals/dtcDataset.model.dart' show DtcCode;
import '../../modals/pidDataset.model.dart' as pid_ds;

enum LogLevel { info, success, error }

class LogEntry {
  LogEntry(this.message, this.level) : time = DateTime.now();
  final DateTime time;
  final String message;
  final LogLevel level;

  String get timeLabel {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
}

class DtcRow {
  const DtcRow({required this.code, required this.description, required this.status});
  final String code;
  final String description;
  final String status;
}

/// One lane = one hardcoded dongle IP. Same state names as PFS's PsfLane.
class FlashLane {
  FlashLane({required this.laneNumber, required this.ip});

  final int laneNumber;
  final String ip;

  // ---------------- Dongle ----------------
  final dongleConnected = false.obs;
  final dongleConnecting = false.obs;
  final dongleStatus = 'offline'.obs; // offline (red) | idle (yellow) | online (green)
  final dongleError = ''.obs;
  final firmwareVersion = ''.obs;
  DLLFunctions? dllFunctions;
  bool isDongleBusy = false;
  DateTime? lastEcuReply;

  // ---------------- List No ----------------
  final listNumberController = TextEditingController();
  final isLookingUpListNumber = false.obs;
  final listNumberError = ''.obs;
  final displayListNo = ''.obs;
  final displayModelName = ''.obs;
  final displaySubModelName = ''.obs;
  final ecuName = ''.obs;
  final datasetType = ''.obs;
  all_ds.SubmodelModelecu? matchedEcu;
  int? dtcDatasetId;
  int? pidDatasetId;
  final resolvedFlashFileUrl = RxnString();
  final resolvedFlashFileName = ''.obs;

  // ---------------- Flash ----------------
  final isFlashing = false.obs;
  final flashProgress = 0.0.obs;
  final flashStatus = ''.obs;
  final flashElapsedSeconds = 0.obs;
  final isReconnectingAfterFlash = false.obs;
  final flashPassed = false.obs;
  final flashFailed = false.obs;
  Timer? flashStopwatch;

  // ---------------- DTC ----------------
  final dtcCodes = <DtcCode>[]; // descriptions from the DTC dataset API
  final dtcReadResults = <DtcRow>[].obs;
  final dtcRead = false.obs;
  final dtcRefreshing = false.obs;
  final dtcClearing = false.obs;
  final dtcError = ''.obs;

  // ---------------- PID ----------------
  final liveParameterCodes = <pid_ds.Code>[].obs;
  final livePidValues = <int, String>{}.obs; // key = PID variable id
  final pidPlaying = false.obs;
  final isLoadingPid = false.obs;
  final pidError = ''.obs;
  bool stopPidLoop = false;

    // ---------------- Log ----------------
  final activityLog = <LogEntry>[].obs;

  // ---------------- Box open / minimised (kept per lane) ----------------
  final flashExpanded = true.obs;
  final dtcExpanded = true.obs;
  final pidExpanded = true.obs;
  final logExpanded = true.obs;

  bool get hasJob => resolvedFlashFileUrl.value != null && matchedEcu != null;

  String get formattedElapsed {
    final s = flashElapsedSeconds.value;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  void logActivity(String message, [LogLevel level = LogLevel.info]) {
    activityLog.insert(0, LogEntry(message, level));
    if (activityLog.length > 300) activityLog.removeRange(300, activityLog.length);
  }

  /// Clears everything from the last List No (keeps the dongle connection).
  void clearJob() {
    matchedEcu = null;
    dtcDatasetId = null;
    pidDatasetId = null;
    resolvedFlashFileUrl.value = null;
    resolvedFlashFileName.value = '';
    displayListNo.value = '';
    displayModelName.value = '';
    displaySubModelName.value = '';
    ecuName.value = '';
    datasetType.value = '';
    clearResults();
  }

  void clearResults() {
    flashProgress.value = 0;
    flashStatus.value = '';
    flashElapsedSeconds.value = 0;
    flashPassed.value = false;
    flashFailed.value = false;
    dtcCodes.clear();
    dtcReadResults.clear();
    dtcRead.value = false;
    dtcError.value = '';
    liveParameterCodes.clear();
    livePidValues.clear();
    pidError.value = '';
  }

  void dispose() {
    flashStopwatch?.cancel();
    listNumberController.dispose();
  }
}
