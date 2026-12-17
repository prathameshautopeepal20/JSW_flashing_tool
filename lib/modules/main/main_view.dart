// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../api/api_service.dart';
// import '../../core/constants/app_constants.dart';
// import '../../core/theme/app_colors.dart';
// import '../../widgets/common_widgets.dart';
// import 'main_controller.dart';
// import 'widgets/lane_panel.dart';

// /// Simpson colours for the dongle dot: red Offline, yellow Idle, green Online.
// Color dongleDotColor(String status) => switch (status) {
//       'online' => AppColors.green,
//       'idle' => AppColors.yellow,
//       _ => AppColors.red,
//     };

// class MainView extends GetView<MainController> {
//   const MainView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             _AppBar(controller: controller),
//             _TopDongleBar(controller: controller),
//             Expanded(
//               child: Obx(() => LanePanel(
//                     key: ValueKey(controller.selectedLane.value),
//                     controller: controller,
//                     lane: controller.current,
//                     laneIndex: controller.selectedLane.value,
//                   )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _AppBar extends StatelessWidget {
//   const _AppBar({required this.controller});
//   final MainController controller;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 64,
//       padding: const EdgeInsets.symmetric(horizontal: 18),
//       decoration: const BoxDecoration(
//         color: AppColors.surface,
//         border: Border(bottom: BorderSide(color: AppColors.border)),
//       ),
//       child: Row(
//         children: [
//           const BrandLogo(size: 38),
//           const SizedBox(width: 12),
//           const Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(AppConstants.appName, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
//               Text(AppConstants.appTagline, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
//             ],
//           ),
//           const Spacer(),
//           Obx(() => Pill(
//                 label: 'Dongles ${controller.onlineCount}/${controller.lanes.length}',
//                 color: AppColors.yellow,
//                 icon: Icons.wifi_tethering_rounded,
//               )),
//           const SizedBox(width: 8),
//           Obx(() => Pill(
//                 label: 'Flashing ${controller.flashingCount}',
//                 color: AppColors.blueLight,
//                 icon: Icons.bolt_rounded,
//               )),
//           const SizedBox(width: 8),
//           // Pill(
//           //   label: ApiSession.hasToken ? 'Server OK' : 'Server: no token',
//           //   color: ApiSession.hasToken ? AppColors.green : AppColors.redLight,
//           //   icon: Icons.cloud_rounded,
//           // ),
//           const SizedBox(width: 12),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: AppColors.bgDeep,
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const CircleAvatar(
//                   radius: 13,
//                   backgroundColor: AppColors.blue,
//                   child: Icon(Icons.person_rounded, size: 15, color: Colors.white),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(controller.username, style: const TextStyle(fontWeight: FontWeight.w600)),
//               ],
//             ),
//           ),
//           const SizedBox(width: 6),
//           IconButton(
//             tooltip: 'Logout',
//             onPressed: controller.logout,
//             icon: const Icon(Icons.logout_rounded, color: AppColors.redLight),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// Same idea as Simpson's PsfTopLaneStatusBar: one chip per dongle IP.
// /// Tap the chip = open that lane. Tap the dot = reconnect that dongle.
// class _TopDongleBar extends StatelessWidget {
//   const _TopDongleBar({required this.controller});
//   final MainController controller;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 84,
//       margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(colors: [AppColors.blueDark, AppColors.surface, AppColors.redDark]),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: ScrollConfiguration(
//         behavior: ScrollConfiguration.of(context).copyWith(
//           dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
//         ),
//         child: ListView.separated(
//           scrollDirection: Axis.horizontal,
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
//           itemCount: controller.lanes.length,
//           separatorBuilder: (_, __) => const SizedBox(width: 8),
//           itemBuilder: (_, i) => _chip(i),
//         ),
//       ),
//     );
//   }

//   Widget _chip(int index) {
//     final lane = controller.lanes[index];
//     return Obx(() {
//       final selected = controller.selectedLane.value == index;
//       final status = lane.dongleStatus.value;
//       final model = lane.displayModelName.value;

//       String sub;
//       Color subColor = AppColors.textSecondary;
//       if (lane.isReconnectingAfterFlash.value) {
//         sub = 'Finishing up...';
//       } else if (lane.isFlashing.value) {
//         sub = 'Flashing ${(lane.flashProgress.value * 100).round()}%';
//         subColor = AppColors.blueLight;
//       } else if (lane.flashFailed.value) {
//         sub = 'Flash Failed';
//         subColor = AppColors.redLight;
//       } else if (lane.flashPassed.value) {
//         sub = 'Flash Successful';
//         subColor = AppColors.green;
//       } else {
//         sub = switch (status) { 'online' => 'Online', 'idle' => 'Idle', _ => 'Offline' };
//       }
//       if (model.isNotEmpty) sub = '$sub  •  $model';

//       return Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(14),
//           onTap: () => controller.selectLane(index),
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 200),
//             width: 250,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//             decoration: BoxDecoration(
//               color: selected ? AppColors.blue.withOpacity(0.28) : Colors.white.withOpacity(0.05),
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(
//                 color: selected ? AppColors.blueLight : Colors.white.withOpacity(0.12),
//                 width: selected ? 1.6 : 1,
//               ),
//             ),
//             child: Row(
//               children: [
//                 Tooltip(
//                   message: 'Reconnect dongle',
//                   child: GestureDetector(
//                     behavior: HitTestBehavior.opaque,
//                     onTap: () => controller.reconnectDongleWithFeedback(index),
//                     child: StatusDot(
//                       color: dongleDotColor(status),
//                       pulse: lane.isFlashing.value || lane.dongleConnecting.value,
//                       size: 12,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${lane.laneNumber}.  ${lane.ip}',
//                         overflow: TextOverflow.ellipsis,
//                                                 style: const TextStyle(fontSize: 16, height: 1.15, fontWeight: FontWeight.w800),
//                       ),
//                       const SizedBox(height: 3),
//                       Text(sub,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: TextStyle(fontSize: 12, height: 1.15, color: subColor, fontWeight: FontWeight.w600)),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     });
//   }
// }

// /// Small legend used under the lane panel.
// class DongleLegend extends StatelessWidget {
//   const DongleLegend({super.key});

//   @override
//   Widget build(BuildContext context) {
//     Widget item(Color c, String t) => Padding(
//           padding: const EdgeInsets.only(right: 14),
//           child: Row(mainAxisSize: MainAxisSize.min, children: [
//             Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
//             const SizedBox(width: 6),
//             Text(t, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
//           ]),
//         );
//     return Row(children: [
//       item(AppColors.red, 'Offline'),
//       item(AppColors.yellow, 'Idle (connected)'),
//       item(AppColors.green, 'Online (talking to ECU)'),
//     ]);
//   }
// }


import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../api/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import 'main_controller.dart';
import 'widgets/lane_panel.dart';

/// Simpson colours for the dongle dot: red Offline, yellow Idle, green Online.
Color dongleDotColor(String status) => switch (status) {
      'online' => AppColors.green,
      'idle' => AppColors.yellow,
      _ => AppColors.red,
    };

class MainView extends GetView<MainController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Black header: app bar + dongle bar
            Container(
              color: AppColors.black,
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: AppColors.textOnDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AppBar(controller: controller),
                    _TopDongleBar(controller: controller),
                  ],
                ),
              ),
            ),
            // thin blue -> red line under the header
            Container(
              height: 3,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.blue, AppColors.blueLight, AppColors.red]),
              ),
            ),
            Expanded(
              child: Obx(() => LanePanel(
                    key: ValueKey(controller.selectedLane.value),
                    controller: controller,
                    lane: controller.current,
                    laneIndex: controller.selectedLane.value,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar({required this.controller});
  final MainController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: Row(
        children: [
          const BrandLogo(size: 36),
          const SizedBox(width: 12),
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppConstants.appName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textOnDark)),
              Text(AppConstants.appTagline,
                  style: TextStyle(fontSize: 12, color: AppColors.textOnDarkSoft)),
            ],
          ),
          const Spacer(),
          // Obx(() => _darkPill(
          //       Icons.wifi_tethering_rounded,
          //       'Dongles ${controller.onlineCount}/${controller.lanes.length}',
          //       AppColors.yellow,
          //     )),
          const SizedBox(width: 8),
         // Obx(() => _darkPill(Icons.bolt_rounded, 'Flashing ${controller.flashingCount}', AppColors.blueLight)),
          const SizedBox(width: 8),
          // _darkPill(
          //   Icons.cloud_rounded,
          //   ApiSession.hasToken ? 'Server OK' : 'Server: no token',
          //   ApiSession.hasToken ? AppColors.green : AppColors.redLight,
          // ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 13,
                  backgroundColor: AppColors.blue,
                  child: Icon(Icons.person_rounded, size: 15, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(controller.username,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textOnDark)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Logout',
            onPressed: controller.logout,
            icon: const Icon(Icons.logout_rounded, color: AppColors.redLight),
          ),
        ],
      ),
    );
  }

  static Widget _darkPill(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(color: AppColors.textOnDark, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

/// Same idea as Simpson's PsfTopLaneStatusBar: one chip per dongle IP.
/// Tap the chip = open that lane. Tap the dot = reconnect that dongle.
class _TopDongleBar extends StatelessWidget {
  const _TopDongleBar({required this.controller});
  final MainController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad},
        ),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          itemCount: controller.lanes.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => _chip(i),
        ),
      ),
    );
  }

  Widget _chip(int index) {
    final lane = controller.lanes[index];
    return Obx(() {
      final selected = controller.selectedLane.value == index;
      final status = lane.dongleStatus.value;
      final model = lane.displayModelName.value;

      String sub;
      Color subColor = AppColors.textOnDarkSoft;
      if (lane.isReconnectingAfterFlash.value) {
        sub = 'Finishing up...';
      } else if (lane.isFlashing.value) {
        sub = 'Flashing ${(lane.flashProgress.value * 100).round()}%';
        subColor = const Color(0xFF93C5FD);
      } else if (lane.flashFailed.value) {
        sub = 'Flash Failed';
        subColor = const Color(0xFFFCA5A5);
      } else if (lane.flashPassed.value) {
        sub = 'Flash Successful';
        subColor = const Color(0xFF86EFAC);
      } else {
        sub = switch (status) { 'online' => 'Online', 'idle' => 'Idle', _ => 'Offline' };
      }
      if (model.isNotEmpty) sub = '$sub  •  $model';

      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => controller.selectLane(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 250,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(colors: [AppColors.blue, AppColors.blueDark])
                  : null,
              color: selected ? null : AppColors.blackSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.blueLight : Colors.white.withOpacity(0.10),
              ),
              boxShadow: selected
                  ? [BoxShadow(color: AppColors.blue.withOpacity(0.45), blurRadius: 14, offset: const Offset(0, 4))]
                  : const [],
            ),
            child: Row(
              children: [
                Tooltip(
                  message: 'Reconnect dongle',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => controller.reconnectDongleWithFeedback(index),
                    child: StatusDot(
                      color: dongleDotColor(status),
                      pulse: lane.isFlashing.value || lane.dongleConnecting.value,
                      size: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${lane.laneNumber}.  ${lane.ip}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15.5, height: 1.15, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                      const SizedBox(height: 3),
                      Text(sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.15,
                              color: selected ? Colors.white.withOpacity(0.85) : subColor,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Small legend used under the lane details.
class DongleLegend extends StatelessWidget {
  const DongleLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(t, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ]),
        );
    return Wrap(runSpacing: 6, children: [
      item(AppColors.red, 'Offline'),
      item(AppColors.yellow, 'Idle (connected)'),
      item(AppColors.green, 'Online (talking to ECU)'),
    ]);
  }
}