import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 980;
          return Row(
            children: [
              if (wide) const Expanded(flex: 1, child: _BrandPanel()),
              Expanded(
                flex: 1,
                child: _FormSide(controller: controller, showLogo: !wide),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ═════════════════════════ Left: brand panel ═════════════════════════
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1A3F), AppColors.bg, AppColors.bgDeep],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // soft dot pattern
          const Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          // one blue glow
          Positioned(top: -140, left: -120, child: _glow(AppColors.blue, 460, 0.30)),
          Positioned(bottom: -180, right: -160, child: _glow(AppColors.blueDark, 420, 0.25)),
          // thin accent line on the right edge
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: Container(
              width: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.blue.withOpacity(0),
                    AppColors.blue.withOpacity(0.5),
                    AppColors.blue.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(64, 56, 64, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    BrandLogo(size: 46),
                    SizedBox(width: 14),
                    Text(
                      AppConstants.appName,
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 0.4),
                    ),
                  ],
                ),
                const Spacer(),
                _tag('ECU FLASH STATION'),
                const SizedBox(height: 18),
                const Text(
                  'Smart ECU Flashing',
                  style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800, height: 1.1),
                ),
                ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [AppColors.blueLight, AppColors.blue],
                  ).createShader(r),
                  child: const Text(
                    'for the Production Line',
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const SizedBox(
                  width: 460,
                  child: Text(
                    'Connect, flash, read DTC and monitor live parameters on '
                    'multiple lanes.',
                    style: TextStyle(fontSize: 16.5, height: 1.5, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 36),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  // children: [
                  //   _feature(Icons.wifi_tethering_rounded, 'Auto-connect dongles'),
                  //   _feature(Icons.bolt_rounded, 'Parallel flashing'),
                  //   _feature(Icons.manage_search_rounded, 'Read & clear DTC'),
                  //   _feature(Icons.speed_rounded, 'Live PID'),
                  // ],
                ),
                 const Spacer(),
                Row(
                  children: [
                    Container(width: 24, height: 2, color: AppColors.blue),
                    const SizedBox(width: 10),
                    const Text(
                      '${AppConstants.appName}  ${AppConstants.appVersion}',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, letterSpacing: 0.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _glow(Color c, double size, double opacity) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [c.withOpacity(opacity), c.withOpacity(0)]),
          ),
        ),
      );

  static Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.blue.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.blue.withOpacity(0.35)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.blueLight,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      );

  // all features use the same blue style
  static Widget _feature(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.blueLight, size: 18),
            const SizedBox(width: 10),
            Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.045);
    const gap = 26.0;
    for (double y = gap; y < size.height; y += gap) {
      for (double x = gap; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═════════════════════════ Right: form ═════════════════════════
class _FormSide extends StatelessWidget {
  const _FormSide({required this.controller, required this.showLogo});

  final LoginController controller;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgDeep,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: _LoginForm(controller: controller, showLogo: showLogo),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({required this.controller, required this.showLogo});

  final LoginController controller;
  final bool showLogo;

  InputDecoration _field(String label, IconData icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.blue, width: 1.6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(34, 36, 34, 30),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 50, offset: const Offset(0, 24)),
          BoxShadow(color: AppColors.blue.withOpacity(0.06), blurRadius: 60, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLogo) ...[
            const Center(child: BrandLogo(size: 56)),
            const SizedBox(height: 18),
          ],
          const Text('Welcome back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text(
            'Sign in to continue to the flash station',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: controller.userController,
            textInputAction: TextInputAction.next,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            decoration: _field('User ID', Icons.person_outline_rounded),
          ),
          const SizedBox(height: 16),
          Obx(
            () => TextField(
              controller: controller.passController,
              obscureText: controller.obscure.value,
              onSubmitted: (_) => controller.login(),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              decoration: _field(
                'Password',
                Icons.lock_outline_rounded,
                suffix: IconButton(
                  icon: Icon(
                    controller.obscure.value ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => controller.obscure.toggle(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => controller.rememberMe.toggle(),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: controller.rememberMe.value,
                        onChanged: (v) => controller.rememberMe.value = v ?? false,
                        activeColor: AppColors.blue,
                        checkColor: Colors.white,
                        side: const BorderSide(color: AppColors.textSecondary, width: 1.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Remember password',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Obx(
            () => AnimatedSize(
              duration: const Duration(milliseconds: 200),
              child: controller.error.value.isEmpty
                  ? const SizedBox(height: 26)
                  : Container(
                      margin: const EdgeInsets.symmetric(vertical: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.red.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.red.withOpacity(0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: AppColors.redLight, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.error.value,
                              style: const TextStyle(color: AppColors.redLight, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Obx(
            () => GradientButton(
              label: 'Sign In',
              loadingLabel: 'Signing in...',
              icon: Icons.arrow_forward_rounded,
              colors: const [AppColors.blue, AppColors.blueDark],
              height: 54,
              loading: controller.loading.value,
              onPressed: controller.login,
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Expanded(child: Divider(color: AppColors.border)),
              // Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 12),
              //   // child: Text(
              //   //   'Authorised users only',
              //   //   style: TextStyle(color: AppColors.grey, fontSize: 12),
              //   // ),
              // ),
              Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
        ],
      ),
    );
  }
}