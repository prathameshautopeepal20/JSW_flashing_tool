// Copied from Simpson SiDia PFS (lib/services/connectionWifiService.dart).
// connectDongleForLane() is unchanged. The old single-dongle getDongleMacID()
// and checkStillConnected() were removed: they used Simpson's global App class.
import 'package:ap_diagnostic/usd_diagnostic.dart';
import 'package:ap_dongle_comm/utils/comm_controller_isolate_safe.dart';
import 'package:ap_dongle_comm/utils/dongleComm.dart';
import 'package:ap_dongle_comm/utils/enums/connectivity.dart';
import 'package:ecu_seedkey/ecu_seedkey.dart';
import 'package:flutter/foundation.dart';
import 'package:flash_demo/dongle/dllFunctions.dart';

class ConnectionWifi {

  final Map<String, CommControllerIsolateSafe> _laneCommCache = {};
  final Map<String, DongleComm> _laneDongleCommCache = {};
  final Map<String, UDSDiagnostic> _laneDiagnosticCache = {};

  bool _looksLikeDongleErrorText(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return false;
    try {
      final text = String.fromCharCodes(bytes);
      final lower = text.toLowerCase();
      return lower.contains('no resp') ||
          lower.contains('socket_closed') ||
          lower.contains('error') ||
          lower.contains('timeout');
    } catch (_) {
      return false;
    }
  }

  Future<({String macId, DLLFunctions dll, CommControllerIsolateSafe comm})?>
      connectDongleForLane(
    String ip, {
    String channelId = "00",
    int port = 6888,
  }) async {
    try {
      final alreadyCached = _laneCommCache.containsKey(ip);
      final laneComm = _laneCommCache[ip] ??= CommControllerIsolateSafe();
      print(
          "[Lane $ip] CommControllerIsolateSafe ${alreadyCached ? 'reused' : 'created'}.");

      // Force a clean disconnect on the cached object before a fresh
      // connect attempt, so a stale/half-open socket can't silently
      // block every future retry.
      if (alreadyCached) {
        try {
          await laneComm.disconnect();
          print("[Lane $ip] Cleared stale connection state before retry.");
        } catch (e) {
          print(
              "[Lane $ip] (disconnect before retry threw, continuing anyway: $e)");
        }
      }

      final laneDongleComm = _laneDongleCommCache[ip] ??=
          DongleComm(channelId: channelId, isChannel: true);
      laneDongleComm.comm = laneComm as dynamic;
      print("[Lane $ip] DongleComm ready with channelId: $channelId");

      print("[Lane $ip] Connecting via WiFi...");
      await laneComm.connectWifi1(
        host: ip,
        port: port,
        selectedType: Connectivity.wiFi,
      );
      print("[Lane $ip] WiFi connected.");

      if (!laneComm.isConnected) {
        print(
            "[Lane $ip] ❌ connectWifi1 returned but isConnected is false — treating as a failed connection.");
        return null;
      }

      final laneDiagnostic = _laneDiagnosticCache[ip] ??=
          UDSDiagnostic(laneDongleComm, ECUCalculateSeedkey());
      print("[Lane $ip] UDSDiagnostic ready.");

      print("[Lane $ip] Sending Security Access command...");
      await laneDongleComm.securityAccess();

      print("[Lane $ip] Sending Get MAC ID command...");
      final Uint8List? macResp = await laneDongleComm.getWifiMacId();

      if (_looksLikeDongleErrorText(macResp)) {
        print("[Lane $ip] ❌ Get MAC ID got no real response from the dongle "
            "(\"${String.fromCharCodes(macResp!)}\") — treating as a failed connection.");
        await laneComm.disconnect();
        return null;
      }

      if (macResp == null || macResp.length < 9) {
        print(
            "[Lane $ip] Error: Invalid MAC response (length=${macResp?.length})");
        await laneComm.disconnect();
        return null;
      }

      final macId = [
        macResp[3],
        macResp[4],
        macResp[5],
        macResp[6],
        macResp[7],
        macResp[8]
      ].map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(":");
      print("[Lane $ip] Parsed MAC ID: $macId");

      print("[Lane $ip] Confirming connection with Get Firmware Version...");
      final Uint8List? fwResp = await laneDongleComm.getFirmwareVersion();
      if (_looksLikeDongleErrorText(fwResp) ||
          fwResp == null ||
          fwResp.length < 6) {
        print(
            "[Lane $ip] ❌ Firmware version check failed — connection isn't genuinely stable.");
        await laneComm.disconnect();
        return null;
      }
      final fwVersion =
          '${fwResp[3].toString().padLeft(2, '0')}.${fwResp[4].toString().padLeft(2, '0')}.${fwResp[5].toString().padLeft(2, '0')}';
      print("[Lane $ip] ✅ Confirmed — firmware $fwVersion");

      final dll = DLLFunctions(laneDongleComm, laneDiagnostic);
      print("[Lane $ip] DLLFunctions ready.");

      return (macId: macId, dll: dll, comm: laneComm);
    } catch (e) {
      print("[Lane $ip] Error @connectDongleForLane: $e");
      try {
        await _laneCommCache[ip]?.disconnect();
      } catch (_) {}
      return null;
    }
  }
}
