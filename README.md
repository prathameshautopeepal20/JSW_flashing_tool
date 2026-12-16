# FlashPro — 4-lane ECU flash station (PFS dongle code)

The app has 2 screens: **Login** and **Main**. It uses the same dongle, flash, DTC and PID code as Simpson SiDia PFS.

## Run

```bash
flutter create --platforms=windows,android .   # once: adds the windows/android folders
flutter pub get
flutter run -d windows
```

## Set these first (`lib/core/constants/app_constants.dart`)

| Setting | What it is |
|---|---|
| `loginId` / `loginPassword` | The hardcoded app login. The app checks it on the PC, with no server call. |
| `apiUsername` / `apiPassword` | A server user. The app uses it **only** to get the JWT token that the List No, models, DTC and PID dataset APIs need. If you leave it empty, the dongles still connect but List No lookups will not work. |
| `dongleIps` | The 4 hardcoded dongle IPs, one per lane. |
| `donglePort` | 6888, the same as PFS. |

The server URLs are in `lib/api/app_urls.dart` (same server as Simpson).

## Screen flow

1. **Login**: the hardcoded ID and password, then a background server login to get the token.
2. **Main**
   - **Top bar**: one chip per dongle IP, like Simpson's top lane bar.
     - Dot colours: red = Offline, yellow = Idle (connected), green = Online (talking to the ECU or flashing).
     - Tap a chip to open that lane. Tap the dot to reconnect that dongle.
     - Every dongle connects automatically at start-up and reconnects by itself when it comes back.
   - **Left side**: the List No box. **Get Flash File** finds the model, sub model, ECU and flash file from the List No API, the same way PFS does. Below it are the lane details and the activity log.
   - **Right side**, from top to bottom:
     - **Flashing**: Start Flash shows the progress ring and a PASSED or FAILED result.
     - **DTC**: Read DTC and Clear DTC.
     - **Live PID**: Run PID reads all live parameters again and again until you press Stop PID.
   - All 4 lanes can flash at the same time. You can switch lanes while they are flashing.

## Where the code comes from

| File | From Simpson | Changes |
|---|---|---|
| `apDongleComm-main/`, `ap_diagnostic/`, `ecuSeedkey-main/` | the same 3 packages | none |
| `lib/dongle/pfs_isolate_flash.dart` | `lib/services/pfs_isolate_flash.dart` | import names only |
| `lib/dongle/dllFunctions.dart` | `lib/utils/ui_helper.dart/dllFunctions.dart` | import names only |
| `lib/dongle/getJson_service.dart` | `lib/services/getJson_service.dart` | import names only |
| `lib/dongle/connectionWifiService.dart` | `lib/services/connectionWifiService.dart` | `connectDongleForLane` unchanged; the old global single-dongle methods were removed |
| `lib/modals/*` | the same models | import names only |
| `lib/modules/main/main_controller.dart` | ported from `psf_home_screen_controller.dart` | see below |

`main_controller.dart` keeps the PFS logic:
- dongle connect, status monitor and auto-reconnect
- List No → variant → model → ECU → flash file (D dataset, then T dataset, then the variant file)
- download → hex-to-JSON → isolate flash → reconnect
- read and clear DTC with the DTC dataset descriptions
- PID dataset → `readPid`

Same-protocol lanes flash in parallel. A lane with a different protocol waits for them to finish, the same as PFS.

**Not included in this demo**: ESN, PLC, IGN, harness and continuity test, IQA write, CAN frames, session reports and PDF.

**One difference from PFS**: in PFS, the PID read runs once per tap. Here it keeps reading until you press Stop PID.
