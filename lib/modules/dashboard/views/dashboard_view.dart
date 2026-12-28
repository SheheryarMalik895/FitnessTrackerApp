import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../widgets/add_activity_bottom_sheet.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/notifications_bottom_sheet.dart';
import 'activity_history_tab_view.dart';
import 'home_tab_view.dart';
import 'profile_tab_view.dart';
import 'progress_tab_view.dart';

class DashboardView extends GetView<DashboardViewModel> {
  const DashboardView({super.key});

  void _openAddActivityModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddActivityBottomSheet(
        onAdd: (activity) => controller.addNewActivity(activity),
      ),
    );
  }

  void _openNotificationsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationsBottomSheet(),
    ).whenComplete(controller.markNotificationsAsRead);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isDarkMode.value;

      return Scaffold(
        backgroundColor: ThemeColors.background(isDark),
        body: SafeArea(
          child: Column(
            children: [
              // Top App Bar / Header matching Figma (Shown on Home Tab)
              if (controller.currentTabIndex.value == 0)
                _DashboardHeader(
                  controller: controller,
                  isDark: isDark,
                  onNotificationTap: () => _openNotificationsModal(context),
                  onProfileTap: () => controller.changeTab(3),
                ),

              // Tab Content
              Expanded(
                child: () {
                  switch (controller.currentTabIndex.value) {
                    case 0:
                      return const HomeTabView();
                    case 1:
                      return const ActivityHistoryTabView();
                    case 2:
                      return const ProgressTabView();
                    case 3:
                      return const ProfileTabView();
                    default:
                      return const HomeTabView();
                  }
                }(),
              ),
            ],
          ),
        ),
        // Not on the profile tab, where it would cover the settings.
        floatingActionButton: controller.currentTabIndex.value == 3
            ? null
            : FloatingActionButton(
          onPressed: () => _openAddActivityModal(context),
          backgroundColor: const Color(0xFF00A896),
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: controller.currentTabIndex.value,
          onTabSelected: controller.changeTab,
          isDark: isDark,
        ),
      );
    });
  }
}

class _DashboardHeader extends StatelessWidget {
  final DashboardViewModel controller;
  final bool isDark;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  const _DashboardHeader({
    required this.controller,
    required this.isDark,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Greeting & Date
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.dateLabel.value} · ${controller.greetingText.value}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ThemeColors.textSecondary(isDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hey, ${controller.userName.value}! 👋',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ThemeColors.textPrimary(isDark),
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Right Notification Bell & Avatar
          Row(
            children: [
              // Notification Bell
              InkWell(
                onTap: onNotificationTap,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF10332F) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.2)
                            : const Color(0xFF0F172A).withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        size: 20,
                      ),
                      Obx(
                        () => controller.hasUnreadNotifications
                            ? Positioned(
                                top: 9,
                                right: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF7A00),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF10332F) : Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // User Avatar
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(14),
                child: Obx(() {
                  final initial = controller.userName.value.isNotEmpty
                      ? controller.userName.value[0].toUpperCase()
                      : 'A';
                  return Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A896),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00A896).withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
