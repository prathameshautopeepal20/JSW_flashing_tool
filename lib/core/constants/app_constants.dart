class AppConstants {
  AppConstants._();

  // ---------------- Branding (no client logo) ----------------
  static const String appName = 'ECU Flash Tool';
  static const String appTagline = 'Multi-Lane ECU Flash Station';
  static const String appVersion = 'v1.0';

  // ---------------- Hardcoded app login (checked on this PC only) ----------------
  static const String loginId = 'prathmesh';
  static const String loginPassword = '1234';

  // ---------------- Server account (for the JWT token) ----------------
  // The List No / models / DTC / PID dataset APIs need a JWT token, the same
  // way Simpson gets it from its login API. Put a valid server user here.
  // Left empty = no token is fetched, and List No lookups will fail.
  static const String apiUsername = '';
  static const String apiPassword = '';
  static const String apiMacId = '1234567890'; // same value Simpson sends

  // ---------------- Hardcoded dongles (one per lane) ----------------
  static const List<String> dongleIps = [
    '192.168.0.101',
    '192.168.0.106',
    '192.168.0.108',
    '192.168.0.107',
    //'192.168.0.100',
    //192.168.0.111
    

  ];

  /// Dongle TCP port (same as Simpson PFS: _dongleFlashPort = 6888).
  static const int donglePort = 6888;
}
