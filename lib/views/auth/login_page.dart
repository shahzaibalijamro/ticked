import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/vectors.dart';
import 'package:ticked/controllers/auth_controller.dart';
import 'package:ticked/widgets/checkbox_tile.dart';
import 'package:ticked/widgets/google_sign_in_button.dart';

import 'package:ticked/widgets/text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController controller = Get.find<AuthController>();
  final emailController = TextEditingController();
  final emailFocusNode = FocusNode();
  final passwordController = TextEditingController();
  final passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.offerLegacyImport();
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: ClampingScrollPhysics(),
          padding: const EdgeInsetsGeometry.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 26 + 20,
              ),
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.paleLavender,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      width: 73,
                      height: 74,
                      child: Center(
                        child: Image.asset(
                          AppVectors.tick,
                          color: AppColors.primaryPurple,
                          width: 40,
                          height: 31,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -13,
                      left: -12,
                      child: Center(
                        child: Image.asset(
                          AppVectors.twoPills,
                          height: 20,
                          width: 25,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 21.5,
              ),
              Text(
                "Welcome back",
                style: GoogleFonts.figtree(
                  color: AppColors.darkNavyText,
                  fontWeight: FontWeight.w800,
                  fontSize: 34,
                  height: 1.25,
                ),
              ),
              Text(
                "Log in to sync your tasks across all your devices.",
                style: GoogleFonts.figtree(
                  color: AppColors.lightText,
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                  height: 1.25,
                ),
              ),
              const SizedBox(
                height: 26,
              ),
              Text(
                "Email address",
                style: GoogleFonts.figtree(
                  color: AppColors.darkNavyText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,

                  height: 1.2,
                ),
              ),
              const SizedBox(
                height: 5.5,
              ),
              CustomTextField(
                inputAction: InputAction.next,
                focusNode: emailFocusNode,
                prefixIcon: Icons.email_outlined,
                controller: emailController,
                hint: "Enter your email",
                autoFocused: false,
                minLines: 1,
                maxLines: 1,
              ),
              const SizedBox(
                height: 17.5,
              ),
              Text(
                "Password",
                style: GoogleFonts.figtree(
                  color: AppColors.darkNavyText,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
              const SizedBox(
                height: 5.5,
              ),
              CustomTextField(
                focusNode: passwordFocusNode,
                prefixIcon: Icons.lock_outline_rounded,
                controller: passwordController,
                hint: "Enter your password",
                autoFocused: false,
                minLines: 1,
                isPassword: true,
                maxLines: 1,
              ),

              Obx(
                () {
                  if (controller.errorMsg.value != null) {
                    return Column(
                      children: [
                        const SizedBox(
                          height: 5.5,
                        ),
                        Text(
                          controller.errorMsg.value!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(
                height: 14.01,
              ),
              Row(
                children: [
                  Expanded(
                    child: AppCheckBoxTile(
                      value: controller.rememberMe,
                      onChanged: (value) => controller.toggleRememberMe(),
                      text: "Remember Me",
                    ),
                  ),
                  InkWell(
                    onTap: controller.goToForgotPass,
                    child: Text(
                      "Forgot Password?",
                      style: GoogleFonts.figtree(
                        color: AppColors.textPurple,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 17.01,
              ),
              Obx(() {
                final bool isLoading = controller.isLoading.value;
                return InkWell(
                  onTap: isLoading
                      ? null
                      : () => controller.login(
                          email: emailController.text,
                          password: passwordController.text,
                        ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.primaryPurple,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    width: double.infinity,
                    child: Center(
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.whiteCards,
                              ),
                            )
                          : Text(
                              'Log in',
                              style: GoogleFonts.figtree(
                                color: AppColors.whiteCards,
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                              ),
                            ),
                    ),
                  ),
                );
              }),
              const SizedBox(
                height: 17.01,
              ),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.greyBorder,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Text(
                      "or",
                      style: GoogleFonts.figtree(
                        color: AppColors.lightNavyText,
                        fontWeight: FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.greyBorder,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 13.5,
              ),
              Obx(() {
                final bool isLoading = controller.isLoading.value;
                return GoogleSignInButton(
                  onTap: controller.signInWithGoogle,
                  isLoading: isLoading,
                );
              }),
              const SizedBox(
                height: 10,
              ),
              Obx(() {
                final bool isLoading = controller.isLoading.value;
                return InkWell(
                  onTap: isLoading ? null : controller.continueAsGuest,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.whiteCards,
                      border: BoxBorder.all(color: AppColors.greyBorder),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 10,
                      children: [
                        const Icon(
                          Icons.person_outline,
                          color: AppColors.lightNavyText,
                        ),
                        Text(
                          'Continue as guest',
                          style: GoogleFonts.figtree(
                            color: AppColors.darkNavyText,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(
                height: 20.51,
              ),
              Row(
                spacing: 8,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "New here?",
                    style: GoogleFonts.figtree(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                  InkWell(
                    onTap: controller.goToSignUp,
                    child: Text(
                      "Create an account",
                      style: GoogleFonts.figtree(
                        color: AppColors.textPurple,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 26 + 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
