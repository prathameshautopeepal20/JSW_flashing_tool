// import 'package:flutter/material.dart';

// import '../core/theme/app_colors.dart';

// /// Gradient action button with loading + disabled states.
// class GradientButton extends StatelessWidget {
//   const GradientButton({
//     super.key,
//     required this.label,
//     required this.icon,
//     this.onPressed,
//     this.colors = AppColors.blueGradient,
//     this.loading = false,
//     this.loadingLabel,
//     this.height = 50,
//   });

//   final String label;
//   final IconData icon;
//   final VoidCallback? onPressed;
//   final List<Color> colors;
//   final bool loading;
//   final String? loadingLabel;
//   final double height;

//   @override
//   Widget build(BuildContext context) {
//     final enabled = onPressed != null && !loading;
//     return AnimatedOpacity(
//       duration: const Duration(milliseconds: 200),
//       opacity: enabled || loading ? 1 : 0.35,
//       child: Container(
//         height: height,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(colors: colors),
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: enabled
//               ? [
//                   BoxShadow(
//                     color: colors.first.withOpacity(0.35),
//                     blurRadius: 16,
//                     offset: const Offset(0, 6),
//                   ),
//                 ]
//               : const [],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             borderRadius: BorderRadius.circular(12),
//             onTap: enabled ? onPressed : null,
//             child: Center(
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (loading)
//                     const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
//                     )
//                   else
//                     Icon(icon, color: Colors.white, size: 20),
//                   const SizedBox(width: 10),
//                   Flexible(
//                     child: Text(
//                       loading ? (loadingLabel ?? label) : label,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w700,
//                         fontSize: 15,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// Glowing status dot, optional pulse ring.
// class StatusDot extends StatefulWidget {
//   const StatusDot({super.key, required this.color, this.pulse = false, this.size = 12});

//   final Color color;
//   final bool pulse;
//   final double size;

//   @override
//   State<StatusDot> createState() => _StatusDotState();
// }

// class _StatusDotState extends State<StatusDot> with SingleTickerProviderStateMixin {
//   late final AnimationController _c =
//       AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

//   @override
//   void initState() {
//     super.initState();
//     if (widget.pulse) _c.repeat();
//   }

//   @override
//   void didUpdateWidget(covariant StatusDot oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.pulse && !_c.isAnimating) _c.repeat();
//     if (!widget.pulse && _c.isAnimating) {
//       _c.stop();
//       _c.value = 0;
//     }
//   }

//   @override
//   void dispose() {
//     _c.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final s = widget.size;
//     return SizedBox(
//       width: s * 2.4,
//       height: s * 2.4,
//       child: AnimatedBuilder(
//         animation: _c,
//         builder: (_, __) => Stack(
//           alignment: Alignment.center,
//           children: [
//             if (widget.pulse)
//               Container(
//                 width: s + s * 1.4 * _c.value,
//                 height: s + s * 1.4 * _c.value,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: widget.color.withOpacity(0.5 * (1 - _c.value)),
//                 ),
//               ),
//             Container(
//               width: s,
//               height: s,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: widget.color,
//                 boxShadow: [BoxShadow(color: widget.color.withOpacity(0.75), blurRadius: s * 0.9)],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /// Rounded card with a title row.
// class SectionCard extends StatelessWidget {
//   const SectionCard({
//     super.key,
//     required this.title,
//     required this.icon,
//     required this.child,
//     this.trailing,
//     this.accent = AppColors.blue,
//     this.padding = const EdgeInsets.all(18),
//   });

//   final String title;
//   final IconData icon;
//   final Widget child;
//   final Widget? trailing;
//   final Color accent;
//   final EdgeInsets padding;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: padding,
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(7),
//                 decoration: BoxDecoration(
//                   color: accent.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(9),
//                 ),
//                 child: Icon(icon, size: 18, color: accent),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
//                 ),
//               ),
//               if (trailing != null) trailing!,
//             ],
//           ),
//           const SizedBox(height: 14),
//           child,
//         ],
//       ),
//     );
//   }
// }

// class InfoRow extends StatelessWidget {
//   const InfoRow({super.key, required this.label, required this.value, this.valueColor});

//   final String label;
//   final String value;
//   final Color? valueColor;

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 110,
//             child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13.5,
//                 color: valueColor ?? AppColors.textPrimary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class Pill extends StatelessWidget {
//   const Pill({super.key, required this.label, required this.color, this.icon});

//   final String label;
//   final Color color;
//   final IconData? icon;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.5)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (icon != null) ...[
//             Icon(icon, size: 14, color: color),
//             const SizedBox(width: 6),
//           ],
//           Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
//         ],
//       ),
//     );
//   }
// }

// /// Generic brand mark (no client logo).
// class BrandLogo extends StatelessWidget {
//   const BrandLogo({super.key, this.size = 44});
//   final double size;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: AppColors.brandGradient,
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(size * 0.28),
//         boxShadow: [
//           BoxShadow(color: AppColors.blue.withOpacity(0.4), blurRadius: size * 0.4, offset: const Offset(-2, 2)),
//           BoxShadow(color: AppColors.red.withOpacity(0.35), blurRadius: size * 0.4, offset: const Offset(2, 2)),
//         ],
//       ),
//       child: Icon(Icons.bolt_rounded, color: Colors.white, size: size * 0.62),
//     );
//   }
// }


import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Gradient action button with loading + disabled states.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.colors = AppColors.blueGradient,
    this.loading = false,
    this.loadingLabel,
    this.height = 50,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final bool loading;
  final String? loadingLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled || loading ? 1 : 0.35,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(12),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: colors.first.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                    )
                  else
                    Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      loading ? (loadingLabel ?? label) : label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glowing status dot, optional pulse ring.
class StatusDot extends StatefulWidget {
  const StatusDot({super.key, required this.color, this.pulse = false, this.size = 12});

  final Color color;
  final bool pulse;
  final double size;

  @override
  State<StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<StatusDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !_c.isAnimating) _c.repeat();
    if (!widget.pulse && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 2.4,
      height: s * 2.4,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.pulse)
              Container(
                width: s + s * 1.4 * _c.value,
                height: s + s * 1.4 * _c.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withOpacity(0.5 * (1 - _c.value)),
                ),
              ),
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color,
                boxShadow: [BoxShadow(color: widget.color.withOpacity(0.75), blurRadius: s * 0.9)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded card with a title row.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
    this.accent = AppColors.blue,
    this.padding = const EdgeInsets.all(18),
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;
  final Color accent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Generic brand mark (no client logo).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.brandGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(color: AppColors.blue.withOpacity(0.4), blurRadius: size * 0.4, offset: const Offset(-2, 2)),
          BoxShadow(color: AppColors.red.withOpacity(0.35), blurRadius: size * 0.4, offset: const Offset(2, 2)),
        ],
      ),
      child: Icon(Icons.bolt_rounded, color: Colors.white, size: size * 0.62),
    );
  }
}