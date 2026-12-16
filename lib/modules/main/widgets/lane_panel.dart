import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../modals/pidDataset.model.dart' as pid_ds;
import '../../../widgets/common_widgets.dart';
import '../flash_lane.dart';
import '../main_controller.dart';
import '../main_view.dart';

/// The selected lane: List No on the left, Flashing -> DTC -> PID on the right.
class LanePanel extends StatelessWidget {
  const LanePanel({super.key, required this.controller, required this.lane, required this.laneIndex});

  final MainController controller;
  final FlashLane lane;
  final int laneIndex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final left = [
        _ListNoCard(controller: controller, lane: lane, laneIndex: laneIndex),
        const SizedBox(height: 14),
        _LaneInfoCard(lane: lane),
      ];
      final right = [
        _FlashCard(controller: controller, lane: lane, laneIndex: laneIndex),
        const SizedBox(height: 14),
        _DtcCard(controller: controller, lane: lane, laneIndex: laneIndex),
        const SizedBox(height: 14),
        _PidCard(controller: controller, lane: lane, laneIndex: laneIndex),
      ];

      if (c.maxWidth >= 1000) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 380,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...left,
                    const SizedBox(height: 14),
                    Expanded(child: _LogCard(lane: lane)),
                    const SizedBox(height: 10),
                    const DongleLegend(),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right),
                ),
              ),
            ],
          ),
        );
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...left,
            const SizedBox(height: 14),
            ...right,
            const SizedBox(height: 14),
            SizedBox(height: 240, child: _LogCard(lane: lane)),
          ],
        ),
      );
    });
  }
}

// ═════════════════════════ Left: List No ═════════════════════════
class _ListNoCard extends StatelessWidget {
  const _ListNoCard({required this.controller, required this.lane, required this.laneIndex});
  final MainController controller;
  final FlashLane lane;
  final int laneIndex;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Lane ${lane.laneNumber}  •  List Number',
      icon: Icons.qr_code_scanner_rounded,
      accent: AppColors.yellow,
      child: Obx(() {
        final looking = lane.isLookingUpListNumber.value;
        final locked = lane.isFlashing.value || lane.isReconnectingAfterFlash.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: lane.listNumberController,
              enabled: !looking && !locked,
              autofocus: true,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => controller.onScanListNumberForLane(laneIndex),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 1),
              decoration: const InputDecoration(
                hintText: 'Scan or type List No',
                prefixIcon: Icon(Icons.document_scanner_rounded, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GradientButton(
                    label: 'Get Flash File',
                    loadingLabel: 'Checking...',
                    icon: Icons.cloud_download_rounded,
                    loading: looking,
                    onPressed: locked ? null : () => controller.onScanListNumberForLane(laneIndex),
                  ),
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: 'Reset lane for the next ECU',
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: locked ? null : () => controller.resetLane(laneIndex),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.restart_alt_rounded),
                    ),
                  ),
                ),
              ],
            ),
            if (lane.listNumberError.value.isNotEmpty) ...[
              const SizedBox(height: 10),
              _ErrorLine(text: lane.listNumberError.value),
            ],
          ],
        );
      }),
    );
  }
}

class _LaneInfoCard extends StatelessWidget {
  const _LaneInfoCard({required this.lane});
  final FlashLane lane;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Lane Details',
      icon: Icons.description_rounded,
      child: Obx(() {
        final status = lane.dongleStatus.value;
        final statusText = switch (status) { 'online' => 'Online', 'idle' => 'Idle', _ => 'Offline' };
        return Column(
          children: [
            InfoRow(
              label: 'Dongle',
              value: '${lane.ip}:${AppConstants.donglePort}  ($statusText)',
              valueColor: dongleDotColor(status),
            ),
            if (lane.firmwareVersion.value.isNotEmpty)
              InfoRow(label: 'Firmware', value: lane.firmwareVersion.value),
            if (lane.dongleError.value.isNotEmpty && !lane.dongleConnected.value)
              InfoRow(label: 'Dongle error', value: lane.dongleError.value, valueColor: AppColors.redLight),
            const Divider(height: 18),
            InfoRow(
              label: 'List No',
              value: lane.displayListNo.value.isEmpty ? '-' : lane.displayListNo.value,
              valueColor: AppColors.yellow,
            ),
            InfoRow(label: 'Model', value: _v(lane.displayModelName.value)),
            InfoRow(label: 'Sub Model', value: _v(lane.displaySubModelName.value)),
            InfoRow(label: 'ECU', value: _v(lane.ecuName.value)),
            InfoRow(label: 'Dataset', value: _v(lane.datasetType.value)),
            InfoRow(
              label: 'Flash File',
              value: _v(lane.resolvedFlashFileName.value),
              valueColor: AppColors.blueLight,
            ),
          ],
        );
      }),
    );
  }

  static String _v(String s) => s.isEmpty ? '-' : s;
}

// ═════════════════════════ Right 1: Flashing ═════════════════════════
class _FlashCard extends StatelessWidget {
  const _FlashCard({required this.controller, required this.lane, required this.laneIndex});
  final MainController controller;
  final FlashLane lane;
  final int laneIndex;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Flashing',
      icon: Icons.bolt_rounded,
      accent: AppColors.red,
      child: Obx(() {
        final flashing = lane.isFlashing.value;
        final reconnecting = lane.isReconnectingAfterFlash.value;
        final passed = lane.flashPassed.value;
        final failed = lane.flashFailed.value;
        final p = lane.flashProgress.value;
        final color = failed ? AppColors.red : (passed ? AppColors.green : AppColors.blue);
        final canFlash = lane.resolvedFlashFileUrl.value != null &&
            lane.dongleConnected.value &&
            !flashing &&
            !reconnecting &&
            !lane.pidPlaying.value &&
            !lane.dtcRefreshing.value &&
            !lane.dtcClearing.value;
        final statusText = lane.flashStatus.value.isEmpty
            ? (lane.resolvedFlashFileUrl.value == null
                ? 'Enter a List No to load the flash file'
                : 'Ready - press Start Flash')
            : lane.flashStatus.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: p,
                        strokeWidth: 10,
                        backgroundColor: AppColors.bgDeep,
                        color: color,
                      ),
                      Center(
                        child: Text('${(p * 100).toStringAsFixed(0)}%',
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(statusText,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: failed ? AppColors.redLight : AppColors.textPrimary)),
                      const SizedBox(height: 8),
                      InfoRow(label: 'Elapsed', value: lane.formattedElapsed),
                      InfoRow(label: 'ECU', value: lane.ecuName.value.isEmpty ? '-' : lane.ecuName.value),
                      if (reconnecting)
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: _LoadingLine(text: 'Reconnecting dongle after flash...'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 190,
                  child: GradientButton(
                    label: passed || failed ? 'Flash Again' : 'Start Flash',
                    loadingLabel: 'Flashing ${(p * 100).toStringAsFixed(0)}%',
                    icon: Icons.bolt_rounded,
                    colors: AppColors.redGradient,
                    height: 56,
                    loading: flashing,
                    onPressed: canFlash ? () => controller.onStartFlash(laneIndex) : null,
                  ),
                ),
              ],
            ),
            if (passed || failed) ...[
              const SizedBox(height: 14),
              _ResultBanner(
                ok: passed,
                title: passed ? 'FLASH PASSED' : 'FLASH FAILED',
                text: passed
                    ? 'Completed in ${lane.formattedElapsed}. Next: Read DTC.'
                    : lane.flashStatus.value.replaceFirst('Flash Failed: ', ''),
              ),
            ],
          ],
        );
      }),
    );
  }
}

// ═════════════════════════ Right 2: DTC ═════════════════════════
class _DtcCard extends StatelessWidget {
  const _DtcCard({required this.controller, required this.lane, required this.laneIndex});
  final MainController controller;
  final FlashLane lane;
  final int laneIndex;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final reading = lane.dtcRefreshing.value;
      final clearing = lane.dtcClearing.value;
      final rows = lane.dtcReadResults.toList();
      final ready = lane.matchedEcu != null &&
          lane.displayListNo.value.isNotEmpty &&
          lane.dongleConnected.value &&
          !lane.isFlashing.value &&
          !lane.isReconnectingAfterFlash.value &&
          !lane.pidPlaying.value;

      Widget body;
      if (reading || clearing) {
        body = _LoadingLine(text: clearing ? 'Clearing DTC...' : 'Reading DTC from ECU...');
      } else if (lane.dtcError.value.isNotEmpty) {
        body = _ErrorLine(text: lane.dtcError.value);
      } else if (!lane.dtcRead.value) {
        body = const Text('Press Read DTC after flashing.', style: TextStyle(color: AppColors.textSecondary));
      } else if (rows.isEmpty) {
        body = const Row(children: [
          Icon(Icons.check_circle_rounded, color: AppColors.green),
          SizedBox(width: 10),
          Text('No DTC found', style: TextStyle(fontWeight: FontWeight.w600)),
        ]);
      } else {
        body = Column(children: rows.map((r) => _DtcRowTile(row: r)).toList());
      }

      return SectionCard(
        title: 'DTC',
        icon: Icons.manage_search_rounded,
        accent: AppColors.red,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 140,
              height: 40,
              child: GradientButton(
                label: 'Read DTC',
                icon: Icons.manage_search_rounded,
                height: 40,
                loading: reading,
                onPressed: ready && !clearing ? () => controller.readLiveDtcForLane(laneIndex) : null,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 140,
              height: 40,
              child: GradientButton(
                label: 'Clear DTC',
                icon: Icons.delete_sweep_rounded,
                colors: AppColors.redGradient,
                height: 40,
                loading: clearing,
                onPressed: ready && !reading && lane.dtcRead.value
                    ? () => controller.clearDtcForLane(laneIndex)
                    : null,
              ),
            ),
          ],
        ),
        child: body,
      );
    });
  }
}

class _DtcRowTile extends StatelessWidget {
  const _DtcRowTile({required this.row});
  final DtcRow row;

  @override
  Widget build(BuildContext context) {
    final s = row.status.toLowerCase();
    final color = s.contains('active') ? AppColors.red : (s.contains('pend') ? AppColors.blueLight : AppColors.yellow);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.bgDeep,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(row.code,
                style: const TextStyle(
                    color: AppColors.redLight, fontWeight: FontWeight.w800, fontFamily: 'Consolas', fontSize: 15)),
          ),
          Expanded(child: Text(row.description)),
          const SizedBox(width: 8),
          Flexible(child: Pill(label: row.status, color: color)),
        ],
      ),
    );
  }
}

// ═════════════════════════ Right 3: Live PID ═════════════════════════
class _PidCard extends StatelessWidget {
  const _PidCard({required this.controller, required this.lane, required this.laneIndex});
  final MainController controller;
  final FlashLane lane;
  final int laneIndex;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final playing = lane.pidPlaying.value;
      final codes = lane.liveParameterCodes.toList();
      final values = Map<int, String>.from(lane.livePidValues);
      final ready = lane.matchedEcu != null &&
          lane.displayListNo.value.isNotEmpty &&
          lane.dongleConnected.value &&
          !lane.isFlashing.value &&
          !lane.isReconnectingAfterFlash.value &&
          !lane.dtcRefreshing.value &&
          !lane.dtcClearing.value;

      final variables = <(pid_ds.PiCodeVariables, String)>[
        for (final code in codes)
          for (final v in code.piCodeVariable ?? <pid_ds.PiCodeVariables>[])
            if (v.id != null) (v, values[v.id!] ?? '--'),
      ];

      Widget body;
      if (lane.isLoadingPid.value) {
        body = const _LoadingLine(text: 'Loading PID list...');
      } else if (lane.pidError.value.isNotEmpty && variables.isEmpty) {
        body = _ErrorLine(text: lane.pidError.value);
      } else if (variables.isEmpty) {
        body = const Text('Press Run PID after Read DTC.', style: TextStyle(color: AppColors.textSecondary));
      } else {
        body = Wrap(
          spacing: 12,
          runSpacing: 12,
          children: variables.map((e) => _PidTile(variable: e.$1, value: e.$2, live: playing)).toList(),
        );
      }

      return SectionCard(
        title: 'Live PID',
        icon: Icons.speed_rounded,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (playing) ...[
              const StatusDot(color: AppColors.red, pulse: true, size: 8),
              const Text('LIVE',
                  style: TextStyle(color: AppColors.redLight, fontWeight: FontWeight.w800, fontSize: 12)),
              const SizedBox(width: 10),
            ],
            SizedBox(
              width: 140,
              height: 40,
              child: GradientButton(
                label: playing ? 'Stop PID' : 'Run PID',
                icon: playing ? Icons.stop_circle_rounded : Icons.play_arrow_rounded,
                colors: playing ? AppColors.redGradient : AppColors.blueGradient,
                height: 40,
                onPressed: playing || ready ? () => controller.togglePidPlaybackForLane(laneIndex) : null,
              ),
            ),
          ],
        ),
        child: body,
      );
    });
  }
}

class _PidTile extends StatelessWidget {
  const _PidTile({required this.variable, required this.value, required this.live});
  final pid_ds.PiCodeVariables variable;
  final String value;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final unit = variable.unit ?? '';
    final shown = unit.isNotEmpty && value.endsWith(unit) ? value.substring(0, value.length - unit.length).trim() : value;
    return Container(
      width: 210,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(variable.shortName ?? variable.longName ?? 'PID',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(shown,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: live ? AppColors.textPrimary : AppColors.textSecondary)),
              ),
              const SizedBox(width: 4),
              Text(unit, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ Activity log ═════════════════════════
class _LogCard extends StatelessWidget {
  const _LogCard({required this.lane});
  final FlashLane lane;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Row(children: [
              Icon(Icons.terminal_rounded, size: 16, color: AppColors.blueLight),
              SizedBox(width: 8),
              Text('Activity Log', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: Obx(() {
              final logs = lane.activityLog.toList();
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                itemCount: logs.length,
                itemBuilder: (_, i) {
                  final l = logs[i];
                  final color = switch (l.level) {
                    LogLevel.success => AppColors.green,
                    LogLevel.error => AppColors.redLight,
                    LogLevel.info => AppColors.textPrimary,
                  };
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(
                        width: 64,
                        child: Text(l.timeLabel,
                            style: const TextStyle(color: AppColors.grey, fontSize: 11.5, fontFamily: 'Consolas')),
                      ),
                      Expanded(child: Text(l.message, style: TextStyle(color: color, fontSize: 12.5))),
                    ]),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ Small helpers ═════════════════════════
class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.ok, required this.title, required this.text});
  final bool ok;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.green : AppColors.red;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Row(children: [
        Icon(ok ? Icons.verified_rounded : Icons.error_rounded, color: color, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
            Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.error_outline_rounded, color: AppColors.redLight, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(color: AppColors.redLight, fontSize: 13))),
    ]);
  }
}

class _LoadingLine extends StatelessWidget {
  const _LoadingLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2)),
      const SizedBox(width: 12),
      Flexible(child: Text(text, style: const TextStyle(color: AppColors.textSecondary))),
    ]);
  }
}
