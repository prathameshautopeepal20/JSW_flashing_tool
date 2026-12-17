// import 'dart:async';
// import 'dart:convert';
// import 'dart:isolate';
// import 'dart:typed_data' show Uint8List;
// import 'package:ap_diagnostic/enum/seedkeyIndexType.dart';
// import 'package:ap_diagnostic/models/flashingMtrixModel.dart';
// import 'package:ap_diagnostic/structure/flash_structures.dart';
// import 'package:ap_diagnostic/usd_diagnostic.dart';
// import 'package:ap_dongle_comm/utils/comm_controller_isolate_safe.dart';
// import 'package:ap_dongle_comm/utils/dongleComm.dart';
// import 'package:ap_dongle_comm/utils/enums/connectivity.dart';
// import 'package:ap_dongle_comm/utils/enums/protocol.dart';
// import 'package:ecu_seedkey/ecu_seedkey.dart';
// import 'package:ap_diagnostic/enum/readDTCIndex.dart' show ReadDtcIndex;
// import 'package:ap_diagnostic/enum/writeParameter.dart';
// import 'package:ap_diagnostic/models/writeParameterPIDModel.dart';


// class IsolateVariant {
//   final int? pidId;
//   final String? pidName;
//   final String? datatype;
//   final bool? isBitcoded;
//   final int? noofBits;
//   final int? noOfBytes;
//   final double? offset;
//   final double? resolution;
//   final int? startBit;
//   final int? startByte;
//   final String? unit;

//   IsolateVariant({
//     this.pidId, this.pidName, this.datatype, this.isBitcoded,
//     this.noofBits, this.noOfBytes, this.offset, this.resolution,
//     this.startBit, this.startByte, this.unit,
//   });
// }

// class PfsFlashArgs {
//   final String host;
//   final int port;
//   final String protocolName; // e.g. "ISO15765_1MB_11BIT_CAN"
//   final String protocolHex; // e.g. "04"
//   final String txHeader;
//   final String rxHeader;
//   final String flashJson;
//   final String interpreter;
//   final String seedKeyAlgo; // e.g. "SIMPSON_MDCS162_SECURITY"
//   final int laneNumber; // for logging only

//   // ── IQA write, done on this SAME still-open connection ──
//   final bool doIqaWrite;
//   final String? iqaWritePamIndex;   // e.g. "UDS_DS1003_SK0102"
//   final String? iqaSeedKeyIndex;    // e.g. "SIMPSON_MDCS162_SECURITY"
//   final String? iqaWritePid;
//   final int? iqaWriteInputSize;
//   final Uint8List? iqaWriteInput;
//   final String? iqaPid;
//   final int? iqaStartByte;
//   final int? iqaTotalBytes;
//   final List<IsolateVariant> iqaVariantList;

//   // ── DTC read, done on this SAME still-open connection ──
//   final bool doDtcRead;
//   final String? readDtcIndexName; // e.g. "UDS_3BYTE_DTC"

//   PfsFlashArgs({
//     required this.host,
//     required this.port,
//     required this.protocolName,
//     required this.protocolHex,
//     required this.txHeader,
//     required this.rxHeader,
//     required this.flashJson,
//     required this.interpreter,
//     required this.seedKeyAlgo,
//     required this.laneNumber,
//     this.doIqaWrite = false,
//     this.iqaWritePamIndex,
//     this.iqaSeedKeyIndex,
//     this.iqaWritePid,
//     this.iqaWriteInputSize,
//     this.iqaWriteInput,
//     this.iqaPid,
//     this.iqaStartByte,
//     this.iqaTotalBytes,
//     this.iqaVariantList = const [],
//     this.doDtcRead = false,
//     this.readDtcIndexName,
//   });
// }


// class PfsFlashMessage {
//   final String type;
//   final double? percent;
//   final String? result;
//   final SendPort? controlPort;
//   final String? iqaWriteStatus;
//   final List<String>? dtcReadResults; // raw "CODE - status" strings

//   PfsFlashMessage.progress(this.percent)
//       : type = 'progress',
//         result = null,
//         controlPort = null,
//         iqaWriteStatus = null,
//         dtcReadResults = null;
//   PfsFlashMessage.done(this.result, {this.iqaWriteStatus, this.dtcReadResults})
//       : type = 'done',
//         percent = null,
//         controlPort = null;
//   PfsFlashMessage.error(this.result)
//       : type = 'error',
//         percent = null,
//         controlPort = null,
//         iqaWriteStatus = null,
//         dtcReadResults = null;
//   PfsFlashMessage.controlPort(this.controlPort)
//       : type = 'controlPort',
//         percent = null,
//         result = null,
//         iqaWriteStatus = null,
//         dtcReadResults = null;
//   PfsFlashMessage.closed()
//       : type = 'closed',
//         percent = null,
//         result = null,
//         controlPort = null,
//         iqaWriteStatus = null,
//         dtcReadResults = null;
// }


// bool _looksLikeNoResponse(List<int>? bytes) {
//   if (bytes == null || bytes.isEmpty) return false;
//   try {
//     final text = String.fromCharCodes(bytes).toLowerCase();
//     return text.contains('no resp') || text.contains('socket_closed');
//   } catch (_) {
//     return false;
//   }
// }

// /// Call this from the main isolate with Isolate.spawn. It expects
// /// [initialMessage] to be a 2-element List: [SendPort, PfsFlashArgs].
// void pfsFlashIsolateEntry(List<dynamic> initialMessage) async {
//   final SendPort mainSendPort = initialMessage[0] as SendPort;
//   final PfsFlashArgs args = initialMessage[1] as PfsFlashArgs;

//   Timer? progressTimer;
//   UDSDiagnostic? uds;
//   CommControllerIsolateSafe? comm;

//   // The main isolate uses this port to tell us "it's safe now" once no
//   // other lane is mid-flash. Hand its sendPort over first thing, before
//   // doing anything else, so the main isolate has it on file for the
//   // entire lifetime of this flash.
//   final controlPort = ReceivePort();
//   mainSendPort.send(PfsFlashMessage.controlPort(controlPort.sendPort));

//   void reportError(String msg) {
//     print('❌ [Lane ${args.laneNumber} isolate] $msg');
//     mainSendPort.send(PfsFlashMessage.error(msg));
//   }
// //   Future<String> _writeIqaInIsolate(DongleComm dongleComm, PfsFlashArgs args) async {
// //   // TODO: not yet implemented — needs the real DongleComm/UDSDiagnostic
// //   // write-PID method signature to complete safely.
// //   throw UnimplementedError('IQA write inside isolate not yet wired up');
// // }

//   // Shared teardown path for BOTH the success and failure branches.
//   // Whatever happened, hold the socket open and idle — generating zero
//   // network traffic — until the main isolate confirms no other lane is
//   // still actively flashing. Only then close it, so a finishing lane
//   // can never disrupt one that's still mid-transfer, regardless of how
//   // "clean" the close itself is.
//   Future<void> waitThenDisconnect() async {
//     try {
//       print('⏸️ [Lane ${args.laneNumber} isolate] flash finished — '
//           'holding connection open, waiting for "safe to close" signal...');
//       await controlPort.first; // blocks until main isolate sends 'proceed'
//     } catch (e) {
//       print('⚠️ [Lane ${args.laneNumber} isolate] control port error '
//           '(closing anyway): $e');
//     } finally {
//       controlPort.close();
//     }

//     try {
//       await comm?.disconnect();
//       print('🔌 [Lane ${args.laneNumber} isolate] socket closed gracefully '
//           '(deferred until safe)');
//     } catch (e) {
//       print(
//           '⚠️ [Lane ${args.laneNumber} isolate] graceful disconnect failed (non-fatal): $e');
//     }

//     mainSendPort.send(PfsFlashMessage.closed());
//   }

//   try {
//     print(
//         '🚀 [Lane ${args.laneNumber} isolate] starting — own fresh connection to ${args.host}:${args.port}');

//     // Step 1: brand-new connection, created entirely inside this isolate.
//     comm = CommControllerIsolateSafe();
//     await comm.connectWifi1(
//       host: args.host,
//       port: args.port,
//       selectedType: Connectivity.wiFi,
//     );

//     if (!comm.isConnected) {
//       reportError('Could not connect to dongle at ${args.host}:${args.port}');
//       await waitThenDisconnect();
//       return;
//     }

//     final dongleComm =
//         DongleComm(comm: comm as dynamic, isChannel: true, channelId: '00');

//     print('🔐 [Lane ${args.laneNumber} isolate] sending Security Access...');
//     final secAccessResp = await dongleComm.securityAccess();
//     if (secAccessResp == null || _looksLikeNoResponse(secAccessResp)) {
//       reportError(
//           'Security Access failed — dongle at ${args.host}:${args.port} did not respond '
//           '(likely not settled yet after reconnect)');
//       await waitThenDisconnect();
//       return;
//     }
//        print('✅ [Lane ${args.laneNumber} isolate] Security Access response: '
//         '${secAccessResp.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');

//     // Dongle answers 20 02 <ch> 01 35 to everything when it is locked
//     // (wrong dongle security key) — stop here with a clear message.
//     final fw = await dongleComm.getFirmwareVersion();
//     final locked = fw != null &&
//         fw.length >= 5 &&
//         fw[0] == 0x20 && fw[1] == 0x02 && fw[3] == 0x01 && fw[4] == 0x35;
//     if (locked) {
//       reportError('Dongle refused all commands (code 0x35) — dongle security key '
//           'does not match this dongle. Check securityAccess() in dongleComm.dart.');
//       await waitThenDisconnect();
//       return;
//     }

//     // Get MAC ID is now treated as fatal too — if the dongle went
//     // silent right after appearing to pass Security Access, it's not
//     // genuinely there, and continuing just wastes minutes failing
//     // later inside flashInterpreter instead of failing fast here.
//     final macResp = await dongleComm.getWifiMacId();
//     if (macResp != null && _looksLikeNoResponse(macResp)) {
//       reportError(
//           'Get MAC ID got no real response — dongle at ${args.host}:${args.port} is not answering');
//       await waitThenDisconnect();
//       return;
//     }
//     if (macResp != null) {
//       print('✅ [Lane ${args.laneNumber} isolate] Get MAC ID response: '
//           '${macResp.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
//     } else {
//       print(
//           '⚠️ [Lane ${args.laneNumber} isolate] Get MAC ID returned null (non-fatal, continuing)');
//     }

//     final protoValue = args.protocolName.replaceAll('-', '_');
//     Protocol? matchedProtocol;
//     for (final p in Protocol.values) {
//       if (p.name == protoValue) {
//         matchedProtocol = p;
//         break;
//       }
//     }
//     if (matchedProtocol == null) {
//       reportError('No Protocol enum matches "${args.protocolName}"');
//       await waitThenDisconnect();
//       return;
//     }
//     dongleComm.protocol = matchedProtocol;

//         String hx(dynamic r) => r is List<int>
//         ? r.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')
//         : 'null';
//     final protocolInt = int.parse(args.protocolHex, radix: 16);
//     print('⚙️ [Lane ${args.laneNumber} isolate] SetProtocol  -> ${hx(await dongleComm.dongleSetProtocol(protocolInt))}');
//     print('⚙️ [Lane ${args.laneNumber} isolate] SetTxHeader  -> ${hx(await dongleComm.canSetTxHeader(args.txHeader))}');
//     print('⚙️ [Lane ${args.laneNumber} isolate] SetRxHeader  -> ${hx(await dongleComm.canSetRxHeaderMask(args.rxHeader))}');
//     print('⚙️ [Lane ${args.laneNumber} isolate] StartPadding -> ${hx(await dongleComm.canStartPadding('00'))}');

//     print(
//         '✅ [Lane ${args.laneNumber} isolate] dongle configured — protocol=$matchedProtocol tx=${args.txHeader} rx=${args.rxHeader}');

//     // Step 3: the actual flash, using the real flashInterpreter2 logic.
//     uds = UDSDiagnostic(dongleComm, ECUCalculateSeedKey());

//     final sklFN = args.seedKeyAlgo.replaceAll('-', '_');
//     final jsonMap = jsonDecode(args.flashJson);
//     final jsonData = FlashingMatrixData.fromJson(jsonMap);

//     final seedkeyindx = SEEDKEYINDEXTYPE.values.firstWhere(
//       (e) => e.toString().split('.').last.toUpperCase() == sklFN.toUpperCase(),
//       orElse: () => SEEDKEYINDEXTYPE.values.first,
//     );

//     final flashConfig = FlashConfig(seedKeyIndex: seedkeyindx);

//     progressTimer = Timer.periodic(
//       const Duration(seconds: 2),
//       (_) async {
//         final pct = await uds!.getRuntimeFlashPercent();
//         mainSendPort.send(PfsFlashMessage.progress(pct));
//       },
//     );

//     print('🚀 [Lane ${args.laneNumber} isolate] calling flashInterpreter2...');
//     final result = await uds.flashInterpreter(
//       flashConfig,
//       jsonData.noOfSectors ?? 0,
//       jsonData.sectorData ?? [],
//       args.interpreter,
//     );

//        progressTimer.cancel();
//     progressTimer = null;
//     print('🏁 [Lane ${args.laneNumber} isolate] result: $result');

//        String? iqaWriteStatus;
//     List<String>? dtcReadResults;

//     // ── If flash succeeded, do IQA write + DTC read RIGHT HERE, on
//     // this exact same still-open connection — no disconnect, no
//     // reconnect, so the dongle-recovery-timing failure this was all
//     // built to avoid simply cannot happen anymore. ──
//     if (result == 'NOERROR') {
//       if (args.doIqaWrite && args.iqaWritePamIndex != null) {
//         try {
//           print('🔧 [Lane ${args.laneNumber} isolate] writing IQA on same connection...');

//           final writeIndex = WriteParameterIndex.values.firstWhere(
//             (e) => e.toString().split('.').last == args.iqaWritePamIndex);
//           final seedIndex = SEEDKEYINDEXTYPE.values.firstWhere(
//             (e) => e.toString().split('.').last == args.iqaSeedKeyIndex);

//           final variantDataLists = args.iqaVariantList.map((v) => VariantDataList(
//             datatype: v.datatype,
//             isBitcoded: v.isBitcoded,
//             noofBits: v.noofBits,
//             noOfBytes: v.noOfBytes,
//             offset: v.offset,
//             pidId: v.pidId,
//             pidName: v.pidName,
//             resolution: v.resolution,
//             startBit: v.startBit,
//             startByte: v.startByte,
//             unit: v.unit,
//           )).toList();

//           final pidEntry = WriteParameterPID(
//             seedKeyIndex: seedIndex,
//             writePamIndex: writeIndex,
//             writeInputSize: args.iqaWriteInputSize,
//             writeInput: args.iqaWriteInput,
//             writePid: args.iqaWritePid,
//             pid: args.iqaPid,
//             startByte: args.iqaStartByte,
//             totalBytes: args.iqaTotalBytes,
//             variantList: variantDataLists,
//           );

//           const maxRetries = 4;
//           var delay = const Duration(seconds: 2);
//           for (var attempt = 1; attempt <= maxRetries; attempt++) {
//             final writeResult = await uds.writeParameters(1, writeIndex, [pidEntry]);
//             final status = (writeResult != null && writeResult.isNotEmpty)
//                 ? (writeResult.first as dynamic).status?.toString().toUpperCase()
//                 : null;

//             if (status == 'NOERROR') {
//               iqaWriteStatus = 'IQA write: Successful';
//               break;
//             }
//             if (status != null && status.contains('REQUIREDTIMEDELAYNOTEXPIRED')) {
//               print('   ⏳ [Lane ${args.laneNumber} isolate] IQA ECU busy — retry ${attempt + 1}/$maxRetries in ${delay.inSeconds}s');
//               await Future.delayed(delay);
//               delay *= 2;
//               continue;
//             }
//             iqaWriteStatus = 'IQA write failed: ${status ?? "no response"}';
//             break;
//           }
//           iqaWriteStatus ??= 'IQA write failed: gave up after retries';
//           print('   IQA write result: $iqaWriteStatus');
//         } catch (e) {
//           iqaWriteStatus = 'IQA write failed: $e';
//           print('   ❌ [Lane ${args.laneNumber} isolate] IQA write exception: $e');
//         }
//       }

//       if (args.doDtcRead && args.readDtcIndexName != null) {
//         try {
//           print('🔧 [Lane ${args.laneNumber} isolate] reading DTC on same connection...');
//           final dtcIndex = ReadDtcIndex.values.firstWhere(
//             (e) => e.toString().split('.').last == args.readDtcIndexName);
//           final dtcResp = await uds.readDTC(dtcIndex);
//           if (dtcResp.status == 'NO_ERROR' || dtcResp.status == 'NOERROR') {
//             dtcReadResults = (dtcResp.dtcs ?? [])
//                 .where((row) => row.length >= 2)
//                 .map<String>((row) => '${row[0]} - ${row[1]}')
//                 .toList();
//             print('   DTC read: ${dtcReadResults.length} code(s)');
//           } else {
//             print('   ❌ [Lane ${args.laneNumber} isolate] DTC read failed: ${dtcResp.status}');
//           }
//         } catch (e) {
//           print('   ❌ [Lane ${args.laneNumber} isolate] DTC read exception: $e');
//         }
//       }
//     }

//     // Report the result (plus IQA/DTC, if done) to the main isolate
//     // RIGHT AWAY — the UI/lane state machine should react immediately.
//     // The socket itself is deliberately left open and untouched until
//     // waitThenDisconnect() gets the green light below.
//     mainSendPort.send(PfsFlashMessage.done(result,
//         iqaWriteStatus: iqaWriteStatus, dtcReadResults: dtcReadResults));

//     await waitThenDisconnect();
//   } catch (e, stack) {
//     progressTimer?.cancel();
//     print('❌ [Lane ${args.laneNumber} isolate] exception: $e');
//     print(stack);
//     reportError(e.toString());
//     await waitThenDisconnect();
//   }
// }


import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data' show Uint8List;
import 'package:ap_diagnostic/enum/seedkeyIndexType.dart';
import 'package:ap_diagnostic/models/flashingMtrixModel.dart';
import 'package:ap_diagnostic/structure/flash_structures.dart';
import 'package:ap_diagnostic/usd_diagnostic.dart';
import 'package:ap_dongle_comm/utils/comm_controller_isolate_safe.dart';
import 'package:ap_dongle_comm/utils/dongleComm.dart';
import 'package:ap_dongle_comm/utils/enums/connectivity.dart';
import 'package:ap_dongle_comm/utils/enums/protocol.dart';
import 'package:ecu_seedkey/ecu_seedkey.dart';
import 'package:ap_diagnostic/enum/readDTCIndex.dart' show ReadDtcIndex;
import 'package:ap_diagnostic/enum/writeParameter.dart';
import 'package:ap_diagnostic/models/writeParameterPIDModel.dart';


class IsolateVariant {
  final int? pidId;
  final String? pidName;
  final String? datatype;
  final bool? isBitcoded;
  final int? noofBits;
  final int? noOfBytes;
  final double? offset;
  final double? resolution;
  final int? startBit;
  final int? startByte;
  final String? unit;

  IsolateVariant({
    this.pidId, this.pidName, this.datatype, this.isBitcoded,
    this.noofBits, this.noOfBytes, this.offset, this.resolution,
    this.startBit, this.startByte, this.unit,
  });
}

class PfsFlashArgs {
  final String host;
  final int port;
  final String protocolName; // e.g. "ISO15765_1MB_11BIT_CAN"
  final String protocolHex; // e.g. "04"
  final String txHeader;
  final String rxHeader;
  final String flashJson;
  final String interpreter;
  final String seedKeyAlgo; // e.g. "SIMPSON_MDCS162_SECURITY"
  final int laneNumber; // for logging only

  // ── IQA write, done on this SAME still-open connection ──
  final bool doIqaWrite;
  final String? iqaWritePamIndex;   // e.g. "UDS_DS1003_SK0102"
  final String? iqaSeedKeyIndex;    // e.g. "SIMPSON_MDCS162_SECURITY"
  final String? iqaWritePid;
  final int? iqaWriteInputSize;
  final Uint8List? iqaWriteInput;
  final String? iqaPid;
  final int? iqaStartByte;
  final int? iqaTotalBytes;
  final List<IsolateVariant> iqaVariantList;

  // ── DTC read, done on this SAME still-open connection ──
  final bool doDtcRead;
  final String? readDtcIndexName; // e.g. "UDS_3BYTE_DTC"

  PfsFlashArgs({
    required this.host,
    required this.port,
    required this.protocolName,
    required this.protocolHex,
    required this.txHeader,
    required this.rxHeader,
    required this.flashJson,
    required this.interpreter,
    required this.seedKeyAlgo,
    required this.laneNumber,
    this.doIqaWrite = false,
    this.iqaWritePamIndex,
    this.iqaSeedKeyIndex,
    this.iqaWritePid,
    this.iqaWriteInputSize,
    this.iqaWriteInput,
    this.iqaPid,
    this.iqaStartByte,
    this.iqaTotalBytes,
    this.iqaVariantList = const [],
    this.doDtcRead = false,
    this.readDtcIndexName,
  });
}


class PfsFlashMessage {
  final String type;
  final double? percent;
  final String? result;
  final SendPort? controlPort;
  final String? iqaWriteStatus;
  final List<String>? dtcReadResults; // raw "CODE - status" strings

  PfsFlashMessage.progress(this.percent)
      : type = 'progress',
        result = null,
        controlPort = null,
        iqaWriteStatus = null,
        dtcReadResults = null;
  PfsFlashMessage.done(this.result, {this.iqaWriteStatus, this.dtcReadResults})
      : type = 'done',
        percent = null,
        controlPort = null;
  PfsFlashMessage.error(this.result)
      : type = 'error',
        percent = null,
        controlPort = null,
        iqaWriteStatus = null,
        dtcReadResults = null;
  PfsFlashMessage.controlPort(this.controlPort)
      : type = 'controlPort',
        percent = null,
        result = null,
        iqaWriteStatus = null,
        dtcReadResults = null;
  PfsFlashMessage.closed()
      : type = 'closed',
        percent = null,
        result = null,
        controlPort = null,
        iqaWriteStatus = null,
        dtcReadResults = null;
}


bool _looksLikeNoResponse(List<int>? bytes) {
  if (bytes == null || bytes.isEmpty) return false;
  try {
    final text = String.fromCharCodes(bytes).toLowerCase();
    return text.contains('no resp') || text.contains('socket_closed');
  } catch (_) {
    return false;
  }
}

/// Call this from the main isolate with Isolate.spawn. It expects
/// [initialMessage] to be a 2-element List: [SendPort, PfsFlashArgs].
void pfsFlashIsolateEntry(List<dynamic> initialMessage) async {
  final SendPort mainSendPort = initialMessage[0] as SendPort;
  final PfsFlashArgs args = initialMessage[1] as PfsFlashArgs;

  Timer? progressTimer;
  UDSDiagnostic? uds;
  CommControllerIsolateSafe? comm;

  // The main isolate uses this port to tell us "it's safe now" once no
  // other lane is mid-flash. Hand its sendPort over first thing, before
  // doing anything else, so the main isolate has it on file for the
  // entire lifetime of this flash.
  final controlPort = ReceivePort();
  mainSendPort.send(PfsFlashMessage.controlPort(controlPort.sendPort));

  void reportError(String msg) {
    print('❌ [Lane ${args.laneNumber} isolate] $msg');
    mainSendPort.send(PfsFlashMessage.error(msg));
  }
//   Future<String> _writeIqaInIsolate(DongleComm dongleComm, PfsFlashArgs args) async {
//   // TODO: not yet implemented — needs the real DongleComm/UDSDiagnostic
//   // write-PID method signature to complete safely.
//   throw UnimplementedError('IQA write inside isolate not yet wired up');
// }

  // Shared teardown path for BOTH the success and failure branches.
  // Whatever happened, hold the socket open and idle — generating zero
  // network traffic — until the main isolate confirms no other lane is
  // still actively flashing. Only then close it, so a finishing lane
  // can never disrupt one that's still mid-transfer, regardless of how
  // "clean" the close itself is.
  Future<void> waitThenDisconnect() async {
    try {
      print('⏸️ [Lane ${args.laneNumber} isolate] flash finished — '
          'holding connection open, waiting for "safe to close" signal...');
      await controlPort.first; // blocks until main isolate sends 'proceed'
    } catch (e) {
      print('⚠️ [Lane ${args.laneNumber} isolate] control port error '
          '(closing anyway): $e');
    } finally {
      controlPort.close();
    }

    try {
      await comm?.disconnect();
      print('🔌 [Lane ${args.laneNumber} isolate] socket closed gracefully '
          '(deferred until safe)');
    } catch (e) {
      print(
          '⚠️ [Lane ${args.laneNumber} isolate] graceful disconnect failed (non-fatal): $e');
    }

    mainSendPort.send(PfsFlashMessage.closed());
  }

  try {
    print(
        '🚀 [Lane ${args.laneNumber} isolate] starting — own fresh connection to ${args.host}:${args.port}');

    // Step 1: brand-new connection, created entirely inside this isolate.
    comm = CommControllerIsolateSafe();
    await comm.connectWifi1(
      host: args.host,
      port: args.port,
      selectedType: Connectivity.wiFi,
    );

    if (!comm.isConnected) {
      reportError('Could not connect to dongle at ${args.host}:${args.port}');
      await waitThenDisconnect();
      return;
    }

    final dongleComm =
        DongleComm(comm: comm as dynamic, isChannel: true, channelId: '00');

    print('🔐 [Lane ${args.laneNumber} isolate] sending Security Access...');
    final secAccessResp = await dongleComm.securityAccess();
    if (secAccessResp == null || _looksLikeNoResponse(secAccessResp)) {
      reportError(
          'Security Access failed — dongle at ${args.host}:${args.port} did not respond '
          '(likely not settled yet after reconnect)');
      await waitThenDisconnect();
      return;
    }
       print('✅ [Lane ${args.laneNumber} isolate] Security Access response: '
        '${secAccessResp.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');

    // Dongle answers 20 02 <ch> 01 35 to everything when it is locked
    // (wrong dongle security key) — stop here with a clear message.
    final fw = await dongleComm.getFirmwareVersion();
    final locked = fw != null &&
        fw.length >= 5 &&
        fw[0] == 0x20 && fw[1] == 0x02 && fw[3] == 0x01 && fw[4] == 0x35;
    if (locked) {
      reportError('Dongle refused all commands (code 0x35) — dongle security key '
          'does not match this dongle. Check securityAccess() in dongleComm.dart.');
      await waitThenDisconnect();
      return;
    }

    // Get MAC ID is now treated as fatal too — if the dongle went
    // silent right after appearing to pass Security Access, it's not
    // genuinely there, and continuing just wastes minutes failing
    // later inside flashInterpreter instead of failing fast here.
    final macResp = await dongleComm.getWifiMacId();
    if (macResp != null && _looksLikeNoResponse(macResp)) {
      reportError(
          'Get MAC ID got no real response — dongle at ${args.host}:${args.port} is not answering');
      await waitThenDisconnect();
      return;
    }
    if (macResp != null) {
      print('✅ [Lane ${args.laneNumber} isolate] Get MAC ID response: '
          '${macResp.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
    } else {
      print(
          '⚠️ [Lane ${args.laneNumber} isolate] Get MAC ID returned null (non-fatal, continuing)');
    }

    final protoValue = args.protocolName.replaceAll('-', '_');
    Protocol? matchedProtocol;
    for (final p in Protocol.values) {
      if (p.name == protoValue) {
        matchedProtocol = p;
        break;
      }
    }
    if (matchedProtocol == null) {
      reportError('No Protocol enum matches "${args.protocolName}"');
      await waitThenDisconnect();
      return;
    }
    dongleComm.protocol = matchedProtocol;

        String hx(dynamic r) => r is List<int>
        ? r.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')
        : 'null';
    final protocolInt = int.parse(args.protocolHex, radix: 16);
    print('⚙️ [Lane ${args.laneNumber} isolate] SetProtocol  -> ${hx(await dongleComm.dongleSetProtocol(protocolInt))}');
    print('⚙️ [Lane ${args.laneNumber} isolate] SetTxHeader  -> ${hx(await dongleComm.canSetTxHeader(args.txHeader))}');
    print('⚙️ [Lane ${args.laneNumber} isolate] SetRxHeader  -> ${hx(await dongleComm.canSetRxHeaderMask(args.rxHeader))}');
    print('⚙️ [Lane ${args.laneNumber} isolate] StartPadding -> ${hx(await dongleComm.canStartPadding('00'))}');

    print(
        '✅ [Lane ${args.laneNumber} isolate] dongle configured — protocol=$matchedProtocol tx=${args.txHeader} rx=${args.rxHeader}');

    // Step 3: the actual flash, using the real flashInterpreter2 logic.
    uds = UDSDiagnostic(dongleComm, ECUCalculateSeedkey());

    final sklFN = args.seedKeyAlgo.replaceAll('-', '_');
    final jsonMap = jsonDecode(args.flashJson);
    final jsonData = FlashingMatrixData.fromJson(jsonMap);

    // Seed-key algo from the API (e.g. RE_SEEDKEY_MONNALISA). Never fall back
    // to another algorithm: a wrong key locks the ECU after a few tries.
    SEEDKEYINDEXTYPE? seedkeyindx;
    for (final e in SEEDKEYINDEXTYPE.values) {
      if (e.name.toUpperCase() == sklFN.toUpperCase()) {
        seedkeyindx = e;
        break;
      }
    }
    if (seedkeyindx == null) {
      reportError('Seed-key algorithm "${args.seedKeyAlgo}" is not supported by ecu_seedkey '
          '(add it to SEEDKEYINDEXTYPE and ECUCalculateSeedkey).');
      await waitThenDisconnect();
      return;
    }
    print('🔑 [Lane ${args.laneNumber} isolate] seed-key algo: ${seedkeyindx.name}');

    final flashConfig = FlashConfig(seedKeyIndex: seedkeyindx);

    progressTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) async {
        final pct = await uds!.getRuntimeFlashPercent();
        mainSendPort.send(PfsFlashMessage.progress(pct));
      },
    );

    print('🚀 [Lane ${args.laneNumber} isolate] calling flashInterpreter2...');
    final result = await uds.flashInterpreter(
      flashConfig,
      jsonData.noOfSectors ?? 0,
      jsonData.sectorData ?? [],
      args.interpreter,
    );

       progressTimer.cancel();
    progressTimer = null;
    print('🏁 [Lane ${args.laneNumber} isolate] result: $result');

       String? iqaWriteStatus;
    List<String>? dtcReadResults;

    // ── If flash succeeded, do IQA write + DTC read RIGHT HERE, on
    // this exact same still-open connection — no disconnect, no
    // reconnect, so the dongle-recovery-timing failure this was all
    // built to avoid simply cannot happen anymore. ──
    if (result == 'NOERROR') {
      if (args.doIqaWrite && args.iqaWritePamIndex != null) {
        try {
          print('🔧 [Lane ${args.laneNumber} isolate] writing IQA on same connection...');

          final writeIndex = WriteParameterIndex.values.firstWhere(
            (e) => e.toString().split('.').last == args.iqaWritePamIndex);
          final seedIndex = SEEDKEYINDEXTYPE.values.firstWhere(
            (e) => e.toString().split('.').last == args.iqaSeedKeyIndex);

          final variantDataLists = args.iqaVariantList.map((v) => VariantDataList(
            datatype: v.datatype,
            isBitcoded: v.isBitcoded,
            noofBits: v.noofBits,
            noOfBytes: v.noOfBytes,
            offset: v.offset,
            pidId: v.pidId,
            pidName: v.pidName,
            resolution: v.resolution,
            startBit: v.startBit,
            startByte: v.startByte,
            unit: v.unit,
          )).toList();

          final pidEntry = WriteParameterPID(
            seedKeyIndex: seedIndex,
            writePamIndex: writeIndex,
            writeInputSize: args.iqaWriteInputSize,
            writeInput: args.iqaWriteInput,
            writePid: args.iqaWritePid,
            pid: args.iqaPid,
            startByte: args.iqaStartByte,
            totalBytes: args.iqaTotalBytes,
            variantList: variantDataLists,
          );

          const maxRetries = 4;
          var delay = const Duration(seconds: 2);
          for (var attempt = 1; attempt <= maxRetries; attempt++) {
            final writeResult = await uds.writeParameters(1, writeIndex, [pidEntry]);
            final status = (writeResult != null && writeResult.isNotEmpty)
                ? (writeResult.first as dynamic).status?.toString().toUpperCase()
                : null;

            if (status == 'NOERROR') {
              iqaWriteStatus = 'IQA write: Successful';
              break;
            }
            if (status != null && status.contains('REQUIREDTIMEDELAYNOTEXPIRED')) {
              print('   ⏳ [Lane ${args.laneNumber} isolate] IQA ECU busy — retry ${attempt + 1}/$maxRetries in ${delay.inSeconds}s');
              await Future.delayed(delay);
              delay *= 2;
              continue;
            }
            iqaWriteStatus = 'IQA write failed: ${status ?? "no response"}';
            break;
          }
          iqaWriteStatus ??= 'IQA write failed: gave up after retries';
          print('   IQA write result: $iqaWriteStatus');
        } catch (e) {
          iqaWriteStatus = 'IQA write failed: $e';
          print('   ❌ [Lane ${args.laneNumber} isolate] IQA write exception: $e');
        }
      }

      if (args.doDtcRead && args.readDtcIndexName != null) {
        try {
          print('🔧 [Lane ${args.laneNumber} isolate] reading DTC on same connection...');
          final dtcIndex = ReadDtcIndex.values.firstWhere(
            (e) => e.toString().split('.').last == args.readDtcIndexName);
          final dtcResp = await uds.readDTC(dtcIndex);
          if (dtcResp.status == 'NO_ERROR' || dtcResp.status == 'NOERROR') {
            dtcReadResults = (dtcResp.dtcs ?? [])
                .where((row) => row.length >= 2)
                .map<String>((row) => '${row[0]} - ${row[1]}')
                .toList();
            print('   DTC read: ${dtcReadResults.length} code(s)');
          } else {
            print('   ❌ [Lane ${args.laneNumber} isolate] DTC read failed: ${dtcResp.status}');
          }
        } catch (e) {
          print('   ❌ [Lane ${args.laneNumber} isolate] DTC read exception: $e');
        }
      }
    }

    // Report the result (plus IQA/DTC, if done) to the main isolate
    // RIGHT AWAY — the UI/lane state machine should react immediately.
    // The socket itself is deliberately left open and untouched until
    // waitThenDisconnect() gets the green light below.
    mainSendPort.send(PfsFlashMessage.done(result,
        iqaWriteStatus: iqaWriteStatus, dtcReadResults: dtcReadResults));

    await waitThenDisconnect();
  } catch (e, stack) {
    progressTimer?.cancel();
    print('❌ [Lane ${args.laneNumber} isolate] exception: $e');
    print(stack);
    reportError(e.toString());
    await waitThenDisconnect();
  }
}