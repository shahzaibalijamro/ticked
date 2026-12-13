import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/pref_keys.dart';
import 'package:ticked/constants/routes.dart';
import 'package:ticked/controllers/utils_controller.dart';
import 'package:ticked/models/user_model.dart';
import 'package:ticked/services/guest_import_service.dart';
import 'package:ticked/services/legacy_migration_service.dart';
import 'package:ticked/services/user_repository.dart';
import 'package:ticked/widgets/confirmation_dialog.dart';

class AuthController extends GetxController {
  final AppUtils utils = Get.find<AppUtils>();
  final UserRepository userRepository = Get.find<UserRepository>();

  final Rxn<User> user = Rxn<User>();
  final RxBool isGuest = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMsg = RxnString();
  final RxBool rememberMe = false.obs;

  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  StreamSubscription<fb.User?>? _userSubscription;
  bool _legacyPromptShown = false;
  bool _isAuthenticating = false;

  @override
  void onInit() {
    super.onInit();
    rememberMe.value =
        utils.getBoolFromPrefs(key: AppPrefKeys.rememberMe) ?? false;
    isGuest.value = utils.getBoolFromPrefs(key: AppPrefKeys.guestMode) ?? false;
    _userSubscription = _auth.userChanges().listen(_onUserChanged);
  }

  Future<bool> restoreSession() async {
    final bool shouldPersist =
        utils.getBoolFromPrefs(key: AppPrefKeys.rememberMe) ?? false;
    if (_auth.currentUser != null && !shouldPersist) {
      await _auth.signOut();
      user.value = null;
    }

    final fb.User? firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      user.value = await _syncUser(firebaseUser);
      isGuest.value = false;
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.guestMode,
        value: false,
      );
      return true;
    }

    final bool isGuestMode =
        utils.getBoolFromPrefs(key: AppPrefKeys.guestMode) ?? false;
    isGuest.value = isGuestMode;
    return isGuestMode;
  }

  void toggleRememberMe() => rememberMe.value = !rememberMe.value;

  void continueAsGuest() async {
    errorMsg.value = null;
    await utils.storeBoolInPrefs(key: AppPrefKeys.guestMode, value: true);
    isGuest.value = true;
    user.value = null;
    Get.offAllNamed(AppRoutes.main);
  }

  void login({required String email, required String password}) async {
    if (isLoading.value) {
      return;
    }
    errorMsg.value = null;

    final String trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      errorMsg.value = 'Please enter your email and password.';
      return;
    }
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMsg.value = 'Please enter a valid email address.';
      return;
    }

    isLoading.value = true;
    _isAuthenticating = true;
    try {
      final fb.UserCredential credential = await _auth
          .signInWithEmailAndPassword(
            email: trimmedEmail,
            password: password,
          );
      final fb.User? firebaseUser = credential.user;
      if (firebaseUser == null) {
        errorMsg.value = 'Could not sign you in. Please try again.';
        return;
      }

      await utils.storeBoolInPrefs(
        key: AppPrefKeys.rememberMe,
        value: rememberMe.value,
      );
      user.value = await _syncUser(firebaseUser);
      isGuest.value = false;
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.guestMode,
        value: false,
      );
      await _offerGuestImport();
      Get.offAllNamed(AppRoutes.main);
    } on fb.FirebaseAuthException catch (e) {
      errorMsg.value = _authErrorMessage(e);
    } catch (_) {
      errorMsg.value = 'Something went wrong. Please try again.';
    } finally {
      _isAuthenticating = false;
      isLoading.value = false;
    }
  }

  void signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (isLoading.value) {
      return;
    }
    errorMsg.value = null;

    final String trimmedName = fullName.trim();
    final String trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.isEmpty) {
      errorMsg.value = 'Cannot have empty fields!';
      return;
    }
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMsg.value = 'Please enter a valid email address.';
      return;
    }
    if (password.length < 8) {
      errorMsg.value = 'Use at least 8 characters for your password.';
      return;
    }

    isLoading.value = true;
    _isAuthenticating = true;
    try {
      final fb.UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: trimmedEmail,
            password: password,
          );
      final fb.User? firebaseUser = credential.user;
      if (firebaseUser == null) {
        errorMsg.value = 'Could not create your account. Please try again.';
        return;
      }

      try {
        await firebaseUser.updateDisplayName(trimmedName);
      } catch (_) {}
      try {
        await userRepository.createUser(
          uid: firebaseUser.uid,
          name: trimmedName,
          email: trimmedEmail,
        );
      } catch (_) {}

      user.value = await _syncUser(_auth.currentUser ?? firebaseUser);
      isGuest.value = false;
      rememberMe.value = true;
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.rememberMe,
        value: true,
      );
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.guestMode,
        value: false,
      );
      await _offerGuestImport();
      Get.offAllNamed(AppRoutes.main);
    } on fb.FirebaseAuthException catch (e) {
      errorMsg.value = _authErrorMessage(e);
    } catch (_) {
      errorMsg.value = 'Something went wrong. Please try again.';
    } finally {
      _isAuthenticating = false;
      isLoading.value = false;
    }
  }

  void signInWithGoogle() async {
    if (isLoading.value) {
      return;
    }
    errorMsg.value = null;

    if (!_isGoogleSignInAvailable) {
      errorMsg.value = 'Google sign-in is not available on this device.';
      return;
    }

    isLoading.value = true;
    _isAuthenticating = true;
    try {
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null) {
        errorMsg.value =
            'Could not retrieve your Google credentials. Please try again.';
        return;
      }

      final fb.OAuthCredential credential = fb.GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final fb.UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final fb.User? firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        errorMsg.value = 'Could not sign you in with Google.';
        return;
      }

      await utils.storeBoolInPrefs(
        key: AppPrefKeys.rememberMe,
        value: rememberMe.value,
      );
      user.value = await _syncUser(firebaseUser);
      isGuest.value = false;
      await utils.storeBoolInPrefs(
        key: AppPrefKeys.guestMode,
        value: false,
      );
      await _offerGuestImport();
      Get.offAllNamed(AppRoutes.main);
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled &&
          e.code != GoogleSignInExceptionCode.interrupted) {
        errorMsg.value = 'Google sign-in failed. Please try again.';
      }
    } on fb.FirebaseAuthException catch (e) {
      errorMsg.value = _authErrorMessage(e);
    } catch (_) {
      errorMsg.value = 'Google sign-in failed. Please try again.';
    } finally {
      _isAuthenticating = false;
      isLoading.value = false;
    }
  }

  void logOut() async {
    await _auth.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await utils.removeKeyFromPrefs(key: AppPrefKeys.rememberMe);
    await utils.storeBoolInPrefs(key: AppPrefKeys.guestMode, value: false);
    user.value = null;
    isGuest.value = false;
    Get.offAllNamed(AppRoutes.login);
  }

  void exitGuestMode() async {
    await utils.removeKeyFromPrefs(key: AppPrefKeys.guestMode);
    user.value = null;
    isGuest.value = false;
    Get.offAllNamed(AppRoutes.login);
  }

  void sendPasswordReset({required String email}) async {
    if (isLoading.value) {
      return;
    }
    errorMsg.value = null;

    final String trimmedEmail = email.trim();
    if (!GetUtils.isEmail(trimmedEmail)) {
      errorMsg.value = 'Please enter a valid email address.';
      return;
    }

    isLoading.value = true;
    try {
      await _auth.sendPasswordResetEmail(email: trimmedEmail);
      _showSuccessSnackbar('Reset link sent to $trimmedEmail');
    } on fb.FirebaseAuthException catch (e) {
      errorMsg.value = _authErrorMessage(e);
    } catch (_) {
      errorMsg.value = 'Could not send the reset link. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> updateName({required String name}) async {
    final fb.User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      return 'No active account found.';
    }

    final String trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return 'Name cannot be empty.';
    }

    try {
      await firebaseUser.updateDisplayName(trimmedName);
      try {
        await userRepository.updateName(
          uid: firebaseUser.uid,
          name: trimmedName,
        );
      } catch (_) {
        return 'Could not save your name. Please try again.';
      }
      final User? currentUser = user.value;
      if (currentUser != null) {
        user.value = currentUser.copyWith(name: trimmedName);
      }
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _authErrorMessage(e);
    } catch (_) {
      return 'Could not update your name. Please try again.';
    }
  }

  Future<String?> requestEmailChange({required String email}) async {
    final fb.User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      return 'No active account found.';
    }

    final String trimmedEmail = email.trim();
    if (!GetUtils.isEmail(trimmedEmail)) {
      return 'Please enter a valid email address.';
    }
    if (trimmedEmail.toLowerCase() ==
        (firebaseUser.email ?? '').toLowerCase()) {
      return 'This is already your email address.';
    }

    try {
      await firebaseUser.verifyBeforeUpdateEmail(trimmedEmail);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _authErrorMessage(e);
    } catch (_) {
      return 'Could not send the verification email. Please try again.';
    }
  }

  Future<void> offerLegacyImport() async {
    if (_legacyPromptShown) {
      return;
    }
    _legacyPromptShown = true;

    final LegacyMigrationService service = LegacyMigrationService(utils: utils);
    final int count = service.legacyTaskCount;
    if (count == 0) {
      return;
    }

    final bool? shouldImport = await Get.dialog<bool>(
      ConfirmationDialog(
        icon: Icons.file_download_done_rounded,
        iconColor: AppColors.primaryPurple,
        iconBackground: AppColors.paleLavender,
        title: 'Keep your local tasks?',
        message:
            'Local accounts are no longer supported. We found $count task${count == 1 ? '' : 's'} from your previous local account. Keep them in guest mode?',
        cancelLabel: 'Not now',
        confirmLabel: 'Keep tasks',
        confirmColor: AppColors.primaryPurple,
        confirmTextColor: AppColors.whiteCards,
      ),
      barrierDismissible: false,
    );

    if (shouldImport == true) {
      await service.migrateToGuest();
    }
  }

  void goToSignUp() {
    errorMsg.value = null;
    Get.toNamed(AppRoutes.register);
  }

  void goToForgotPass() {
    errorMsg.value = null;
    Get.toNamed(AppRoutes.forgotPass);
  }

  void goToLogin() {
    errorMsg.value = null;
    Get.back();
  }

  @override
  void onClose() {
    _userSubscription?.cancel();
    super.onClose();
  }

  Future<void> _onUserChanged(fb.User? firebaseUser) async {
    if (_isAuthenticating) {
      return;
    }
    if (firebaseUser == null) {
      if (!isGuest.value) {
        user.value = null;
      }
      return;
    }
    user.value = await _syncUser(firebaseUser);
    isGuest.value = false;
    await utils.storeBoolInPrefs(key: AppPrefKeys.guestMode, value: false);
  }

  Future<User> _syncUser(fb.User firebaseUser) async {
    try {
      return await userRepository.syncUser(firebaseUser);
    } catch (_) {
      return User(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        email: firebaseUser.email ?? '',
      );
    }
  }

  Future<void> _offerGuestImport() async {
    final GuestImportService service = GuestImportService(utils: utils);
    final int count = service.guestTaskCount;
    final String? uid = _auth.currentUser?.uid;
    if (count == 0 || uid == null) {
      return;
    }

    final bool? shouldImport = await Get.dialog<bool>(
      ConfirmationDialog(
        icon: Icons.file_download_done_rounded,
        iconColor: AppColors.primaryPurple,
        iconBackground: AppColors.paleLavender,
        title: 'Bring your tasks along?',
        message:
            'You have $count task${count == 1 ? '' : 's'} in guest mode. Import them into this account?',
        cancelLabel: 'Not now',
        confirmLabel: 'Import',
        confirmColor: AppColors.primaryPurple,
        confirmTextColor: AppColors.whiteCards,
      ),
      barrierDismissible: false,
    );

    if (shouldImport == true) {
      try {
        await service.importInto(uid: uid);
      } catch (_) {
        _showErrorSnackbar('Could not import your guest tasks.');
      }
    }
  }

  bool get _isGoogleSignInAvailable {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  String _authErrorMessage(fb.FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Use at least 8 characters for your password.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled yet.';
      case 'account-exists-with-different-credential':
        return 'This email is registered with a different sign-in method. Use email and password instead.';
      case 'requires-recent-login':
        return 'Please log out and log in again to make this change.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  void _showSuccessSnackbar(String message) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.primaryPurple,
      borderRadius: 12,
      messageText: Text(
        message,
        style: GoogleFonts.figtree(
          color: AppColors.whiteCards,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      barBlur: 50,
      margin: const EdgeInsets.all(12),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.rawSnackbar(
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.errorBg,
      borderRadius: 12,
      messageText: Text(
        message,
        style: GoogleFonts.figtree(
          color: AppColors.errorText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      barBlur: 50,
      margin: const EdgeInsets.all(12),
    );
  }
}
