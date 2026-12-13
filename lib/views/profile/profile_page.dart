import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/controllers/profile_controller.dart';
import 'package:ticked/widgets/app_bar.dart';
import 'package:ticked/widgets/custom_toggle.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController controller = Get.find<ProfileController>();

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: const BoxDecoration(
            color: AppColors.paleLavender,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(
              Icons.person_rounded,
              size: 62,
              color: AppColors.primaryPurple,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          final String name = controller.userName;
          final String email = controller.userEmail;
          return Column(
            children: [
              Text(
                name,
                textAlign: TextAlign.center,
                style: GoogleFonts.figtree(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavyText,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                email,
                textAlign: TextAlign.center,
                style: GoogleFonts.figtree(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedText,
                  height: 1.3,
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.figtree(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkNavyText,
          height: 1.25,
        ),
      ),
    );
  }

  Widget _buildAccountRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    required BorderRadius borderRadius,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: AppColors.mutedText,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.figtree(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkNavyText,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.figtree(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedText,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteCards,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Obx(() {
        if (controller.isGuest) {
          return _buildGuestAccountContent();
        }
        final String name = controller.userName;
        final String email = controller.userEmail;
        return Column(
          children: [
            _buildAccountRow(
              icon: Icons.person_outline_rounded,
              label: 'Name',
              value: name,
              onTap: controller.openEditNameSheet,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: AppColors.dividerColor,
            ),
            _buildAccountRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: email,
              onTap: controller.openEditEmailSheet,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(18),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildGuestAccountContent() {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 22,
                color: AppColors.mutedText,
              ),
              const SizedBox(width: 14),
              Text(
                'You are browsing as a guest',
                style: GoogleFonts.figtree(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkNavyText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Create an account to sync your tasks across all your devices.',
            style: GoogleFonts.figtree(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.mutedText,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: controller.goToSignUp,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.primaryPurple,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  'Create an account',
                  style: GoogleFonts.figtree(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.whiteCards,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteCards,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Task reminders',
                    style: GoogleFonts.figtree(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkNavyText,
                      height: 1.25,
                    ),
                  ),
                ),
                Obx(() {
                  final bool isEnabled = controller.isRemindersEnabled.value;
                  return CustomToggle(
                    value: isEnabled,
                    onChanged: (value) =>
                        controller.toggleReminders(isEnabled: value),
                  );
                }),
              ],
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: AppColors.dividerColor,
          ),
          Obx(() {
            final bool isEnabled = controller.isRemindersEnabled.value;
            final String formattedTime = controller.formattedReminderTime;
            return AnimatedOpacity(
              opacity: isEnabled ? 1.0 : 0.45,
              duration: const Duration(milliseconds: 200),
              child: InkWell(
                onTap: isEnabled
                    ? () => controller.pickDefaultReminderTime(context: context)
                    : null,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 22,
                        color: AppColors.mutedText,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Default reminder time',
                              style: GoogleFonts.figtree(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkNavyText,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formattedTime,
                              style: GoogleFonts.figtree(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.mutedText,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 24,
                        color: AppColors.mutedText,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLogOutButton() {
    return Obx(() {
      final bool isGuest = controller.isGuest;
      return InkWell(
        onTap: controller.confirmLogOut,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: AppColors.logoutBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.logoutBorder,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppColors.logoutRed,
              ),
              Text(
                isGuest ? 'Exit guest mode' : 'Log out',
                style: GoogleFonts.figtree(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.logoutRed,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 13),
            const MyAppBar(),
            const SizedBox(height: 20),
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildSectionTitle('Account'),
            const SizedBox(height: 10),
            _buildAccountCard(),
            const SizedBox(height: 20),
            _buildSectionTitle('Preferences'),
            const SizedBox(height: 10),
            _buildPreferencesCard(context),
            const SizedBox(height: 20),
            _buildLogOutButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
