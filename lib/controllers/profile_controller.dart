import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/defaults.dart';
import 'package:ticked/constants/pref_keys.dart';
import 'package:ticked/constants/routes.dart';
import 'package:ticked/controllers/auth_controller.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/services/user_repository.dart';
import 'package:ticked/utils/date_time_utils.dart';
import 'package:ticked/widgets/confirmation_dialog.dart';
import 'package:ticked/widgets/edit_profile_field_sheet.dart';

class ProfileController extends GetxController {
  static const TimeOfDay initialDefaultReminderTime = TimeOfDay(
    hour: AppDefaults.reminderHour,
    minute: AppDefaults.reminderMinute,
  );

  final AuthController authController = Get.find<AuthController>();
  final AppUtils utils = Get.find<AppUtils>();
  final UserRepository userRepository = Get.find<UserRepository>();

  final RxBool isRemindersEnabled = true.obs;
  final Rx<TimeOfDay> defaultReminderTime = initialDefaultReminderTime.obs;

  StreamSubscription<Map<String, dynamic>?>? _settingsSubscription;

  bool get isGuest => authController.isGuest.value;

  String get userName =>
      isGuest ? 'Guest' : (authController.user.value?.name ?? 'Guest');

  String get userEmail => isGuest
      ? 'Not signed in'
      : (authController.user.value?.email ?? 'Not signed in');

  String get formattedReminderTime {
    final TimeOfDay time = defaultReminderTime.value;
    return formatDateTimeIntoTime(
      DateTime(2000, 1, 1, time.hour, time.minute),
    );
  }

  @override
  void onInit() {
    super.onInit();
    if (isGuest) {
      _loadGuestPreferences();
    } else {
      _watchCloudPreferences();
    }
  }

  void _loadGuestPreferences() {
    isRemindersEnabled.value =
        utils.getBoolFromPrefs(key: AppPrefKeys.guestRemindersEnabled) ?? true;
    final int hour =
        utils.getIntFromPrefs(key: AppPrefKeys.guestDefaultReminderHour) ??
        AppDefaults.reminderHour;
    final int minute =
        utils.getIntFromPrefs(key: AppPrefKeys.guestDefaultReminderMinute) ??
        AppDefaults.reminderMinute;
    defaultReminderTime.value = TimeOfDay(hour: hour, minute: minute);
  }

  void _watchCloudPreferences() {
    final String? uid = authController.user.value?.uid;
    if (uid == null) {
      return;
    }

    _settingsSubscription = userRepository.watchSettings(uid).listen(
      (Map<String, dynamic>? data) {
        if (data == null) {
          return;
        }
        isRemindersEnabled.value =
            data['remindersEnabled'] as bool? ?? true;
        final int hour =
            data['defaultReminderHour'] as int? ?? AppDefaults.reminderHour;
        final int minute =
            data['defaultReminderMinute'] as int? ?? AppDefaults.reminderMinute;
        defaultReminderTime.value = TimeOfDay(hour: hour, minute: minute);
      },
      onError: (Object error) {
        isRemindersEnabled.value = true;
        defaultReminderTime.value = initialDefaultReminderTime;
      },
    );
  }

  void toggleReminders({required bool isEnabled}) async {
    isRemindersEnabled.value = isEnabled;
    if (isGuest) {
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.guestRemindersEnabled,
        value: isEnabled,
      );
      return;
    }

    final String? uid = authController.user.value?.uid;
    if (uid == null) {
      return;
    }
    try {
      await userRepository.updateSettings(
        uid: uid,
        remindersEnabled: isEnabled,
      );
    } catch (_) {
      _showSnackbar(message: 'Could not save your preference.', isError: true);
    }
  }

  void pickDefaultReminderTime({required BuildContext context}) async {
    if (!isRemindersEnabled.value) {
      return;
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: defaultReminderTime.value,
    );
    if (pickedTime == null) {
      return;
    }

    defaultReminderTime.value = pickedTime;
    if (isGuest) {
      await utils.storeIntInPrefs(
        key: AppPrefKeys.guestDefaultReminderHour,
        value: pickedTime.hour,
      );
      await utils.storeIntInPrefs(
        key: AppPrefKeys.guestDefaultReminderMinute,
        value: pickedTime.minute,
      );
      _showSnackbar(message: 'Default reminder time updated');
      return;
    }

    final String? uid = authController.user.value?.uid;
    if (uid == null) {
      return;
    }
    try {
      await userRepository.updateSettings(
        uid: uid,
        defaultReminderHour: pickedTime.hour,
        defaultReminderMinute: pickedTime.minute,
      );
      _showSnackbar(message: 'Default reminder time updated');
    } catch (_) {
      _showSnackbar(message: 'Could not save your reminder time.', isError: true);
    }
  }

  void openEditNameSheet() {
    if (isGuest) {
      _showSnackbar(
        message: 'Create an account to edit your profile.',
        isError: true,
      );
      return;
    }
    Get.bottomSheet(
      EditProfileFieldSheet(
        title: 'Edit name',
        label: 'Full name',
        hint: 'Enter your name',
        initialValue: authController.user.value?.name ?? '',
        prefixIcon: Icons.person_outline,
        onSave: (value) => updateName(name: value),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  void openEditEmailSheet() {
    if (isGuest) {
      _showSnackbar(
        message: 'Create an account to edit your profile.',
        isError: true,
      );
      return;
    }
    Get.bottomSheet(
      EditProfileFieldSheet(
        title: 'Edit email',
        label: 'Email address',
        hint: 'Enter your email',
        initialValue: authController.user.value?.email ?? '',
        prefixIcon: Icons.email_outlined,
        onSave: (value) => updateEmail(email: value),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  Future<bool> updateName({required String name}) async {
    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      _showSnackbar(message: 'Name cannot be empty', isError: true);
      return false;
    }

    final String? error = await authController.updateName(name: trimmedName);
    if (error != null) {
      _showSnackbar(message: error, isError: true);
      return false;
    }

    Get.back();
    _showSnackbar(message: 'Name updated');
    return true;
  }

  Future<bool> updateEmail({required String email}) async {
    final String trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      _showSnackbar(message: 'Email cannot be empty', isError: true);
      return false;
    }
    if (!GetUtils.isEmail(trimmedEmail)) {
      _showSnackbar(
        message: 'Please enter a valid email address',
        isError: true,
      );
      return false;
    }

    final String? error = await authController.requestEmailChange(
      email: trimmedEmail,
    );
    if (error != null) {
      _showSnackbar(message: error, isError: true);
      return false;
    }

    Get.back();
    _showSnackbar(
      message: 'Verification link sent. Confirm it to finish changing your email.',
    );
    return true;
  }

  void goToSignUp() {
    Get.toNamed(AppRoutes.register);
  }

  void confirmLogOut() async {
    final bool isGuestMode = isGuest;
    final bool? shouldLogOut = await Get.dialog<bool>(
      ConfirmationDialog(
        icon: Icons.logout_rounded,
        iconColor: AppColors.logoutRed,
        iconBackground: AppColors.errorBg,
        title: isGuestMode ? 'Exit guest mode?' : 'Log out?',
        message: isGuestMode
            ? 'Your local tasks will stay on this device.'
            : 'Are you sure you want to log out of your account?',
        cancelLabel: 'Cancel',
        confirmLabel: isGuestMode ? 'Exit' : 'Log out',
        confirmColor: AppColors.logoutRed,
        confirmTextColor: AppColors.whiteCards,
      ),
      barrierDismissible: true,
    );

    if (shouldLogOut != true) {
      return;
    }

    if (isGuestMode) {
      authController.exitGuestMode();
    } else {
      authController.logOut();
    }
  }

  void _showSnackbar({required String message, bool isError = false}) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: isError ? AppColors.errorBg : AppColors.primaryPurple,
      borderRadius: 12,
      messageText: Text(
        message,
        style: GoogleFonts.figtree(
          color: isError ? AppColors.errorText : AppColors.whiteCards,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      barBlur: 50,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  void onClose() {
    _settingsSubscription?.cancel();
    super.onClose();
  }
}
