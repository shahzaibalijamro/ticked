import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/vectors.dart';
import 'package:ticked/controllers/auth_controller.dart';

import 'package:ticked/widgets/text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthController controller = Get.find<AuthController>();
  final emailController = TextEditingController();
  final emailFocusNode = FocusNode();

  @override
  void dispose() {
    emailController.dispose();
    emailFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: controller.goToLogin,
          icon: const Icon(
            PhosphorIconsBold.caretLeft,
            size: 19,
            color: AppColors.lightNavyText,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsGeometry.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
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
                          AppVectors.lock,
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
                "Reset password",
                style: GoogleFonts.figtree(
                  color: AppColors.darkNavyText,
                  fontWeight: FontWeight.w800,
                  fontSize: 34,
                  height: 1.25,
                ),
              ),
              Text(
                "Enter your email and we will send you a reset link.",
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
              Obx(() {
                final errorMsg = controller.errorMsg.value;
                if (errorMsg == null) {
                  return const SizedBox.shrink();
                }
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
              }),
              const SizedBox(
                height: 17.01,
              ),
              Obx(() {
                final bool isLoading = controller.isLoading.value;
                return InkWell(
                  onTap: isLoading
                      ? null
                      : () => controller.sendPasswordReset(
                          email: emailController.text,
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
                              'Send reset link',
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
                height: 20.51,
              ),

              InkWell(
                onTap: controller.goToLogin,
                child: Center(
                  child: Text(
                    "Back to Log in",
                    style: GoogleFonts.figtree(
                      color: AppColors.textPurple,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 20.51,
              ),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.paleLavender,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  spacing: 18,
                  children: [
                    const Icon(
                      Icons.mail_outline,
                      color: AppColors.lightNavyText,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check your inbox',
                            style: GoogleFonts.figtree(
                              color: AppColors.darkNavyText,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              height: 1.25,
                            ),
                          ),
                          Text(
                            'Your reset link will arrive by email.',
                            style: GoogleFonts.figtree(
                              color: AppColors.lightText,
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
