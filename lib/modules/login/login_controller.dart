import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../api/api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../routes/app_pages.dart';

class LoginController extends GetxController {
  final userController = TextEditingController();
  final passController = TextEditingController();

  final obscure = true.obs;
  final loading = false.obs;
  final error = ''.obs;
  final rememberMe = false.obs;

  final ApiService _api = ApiService();
  final GetStorage _box = GetStorage();

  static const _kRemember = 'remember_me';
  static const _kUser = 'saved_user';
  static const _kPass = 'saved_pass';

  @override
  void onInit() {
    super.onInit();
    // Load the saved login when the page opens
    rememberMe.value = _box.read<bool>(_kRemember) ?? false;
    if (rememberMe.value) {
      userController.text = _box.read<String>(_kUser) ?? '';
      passController.text = _box.read<String>(_kPass) ?? '';
    }
  }

  Future<void> login() async {
    if (loading.value) return;
    error.value = '';
    final u = userController.text.trim();
    final p = passController.text;

    if (u.isEmpty || p.isEmpty) {
      error.value = 'Please enter User ID and Password';
      return;
    }
    // 1) Hardcoded app login (no server call)
    if (u != AppConstants.loginId || p != AppConstants.loginPassword) {
      error.value = 'Invalid User ID or Password';
      return;
    }

    // Save or clear the login
    await _box.write(_kRemember, rememberMe.value);
    if (rememberMe.value) {
      await _box.write(_kUser, u);
      await _box.write(_kPass, p);
    } else {
      await _box.remove(_kUser);
      await _box.remove(_kPass);
    }

    loading.value = true;
    try {
      // 2) Server token for the List No / dataset APIs (same login API as Simpson)
      ApiSession.accessToken = null;
      if (AppConstants.apiUsername.isNotEmpty) {
        try {
          ApiSession.accessToken = await _api.loginForToken(
            username: AppConstants.apiUsername,
            password: AppConstants.apiPassword,
            macId: AppConstants.apiMacId,
            deviceType: _deviceType(),
          );
        } catch (e) {
          Get.snackbar('Server login failed', e.toString().replaceFirst('Exception: ', ''),
              snackPosition: SnackPosition.BOTTOM, margin: const EdgeInsets.all(16));
        }
      }
      Get.offAllNamed(AppRoutes.main, arguments: u);
    } finally {
      loading.value = false;
    }
  }

  String _deviceType() {
    if (Platform.isWindows) return 'windows';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'other';
  }

  @override
  void onClose() {
    userController.dispose();
    passController.dispose();
    super.onClose();
  }
}