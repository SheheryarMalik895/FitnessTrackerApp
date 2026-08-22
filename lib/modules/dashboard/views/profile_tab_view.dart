import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class ProfileTabView extends StatefulWidget {
  const ProfileTabView({super.key});

  @override
  State<ProfileTabView> createState() => _ProfileTabViewState();
}

class _ProfileTabViewState extends State<ProfileTabView> {
  final DashboardViewModel _viewModel = Get.find<DashboardViewModel>();

  // 1. Edit Profile Modal
  void _showEditProfileModal(BuildContext context) {
    final nameController = TextEditingController(text: _viewModel.userName.value);
    final user = FirebaseAuth.instance.currentUser;
    final emailController = TextEditingController(text: user?.email ?? 'sheheryar123@gmail.com');
    final isDark = _viewModel.isDarkMode.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0C2421) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Edit Profile',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Update your account information',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Full Name',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: nameController,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: 'Enter your name',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF00A896)),
                filled: true,
                fillColor: isDark ? const Color(0xFF143F3A) : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Email Address',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: emailController,
              enabled: false,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF64748B),
              ),
              decoration: InputDecoration(
                hintText: 'Email address',
                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: isDark ? const Color(0xFF10332F) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  final newName = nameController.text.trim();
                  if (newName.isNotEmpty) {
                    await _viewModel.updateUserName(newName);
                    if (ctx.mounted) Navigator.pop(ctx);
                    Get.snackbar(
                      'Profile Updated! ✅',
                      'Your name has been updated to $newName',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFF00A896),
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A896),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Save Changes',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Edit Goal Dialog
  void _showEditGoalDialog(
    BuildContext context,
    String title,
    String currentValue,
    String unit,
    Function(int) onSave,
  ) {
    final controller = TextEditingController(text: currentValue);
    final isDark = _viewModel.isDarkMode.value;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0C2421) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isDark ? const BorderSide(color: Color(0xFF1B4E47)) : BorderSide.none,
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set your daily target',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                suffixText: unit,
                suffixStyle: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF00A896),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF143F3A) : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                onSave(val);
                Navigator.pop(ctx);
                Get.snackbar(
                  'Goal Updated! 🎯',
                  '$title set to $val $unit',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: const Color(0xFF00A896),
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A896),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // 3. Notifications Bottom Sheet
  void _showNotificationsSheet(BuildContext context) {
    final isDark = _viewModel.isDarkMode.value;
    bool reminders = _viewModel.workoutReminders.value;
    bool alerts = _viewModel.goalAlerts.value;
    bool digest = _viewModel.weeklyDigest.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0C2421) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notification Settings',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close, size: 20, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF00A896),
                title: Text(
                  'Daily Workout Reminders',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Get reminders at your scheduled workout time',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                value: reminders,
                onChanged: (val) {
                  setSheetState(() => reminders = val);
                  _viewModel.savePreferencesSettings(reminders: val);
                },
              ),
              Divider(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFF1F5F9)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF00A896),
                title: Text(
                  'Goal Achievement Alerts',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Celebrate when you hit daily step or calorie targets',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                value: alerts,
                onChanged: (val) {
                  setSheetState(() => alerts = val);
                  _viewModel.savePreferencesSettings(alerts: val);
                },
              ),
              Divider(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFF1F5F9)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF00A896),
                title: Text(
                  'Weekly Progress Digest',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Receive a weekly summary every Sunday evening',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                value: digest,
                onChanged: (val) {
                  setSheetState(() => digest = val);
                  _viewModel.savePreferencesSettings(digest: val);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // 4. Privacy & Security Bottom Sheet
  void _showPrivacySheet(BuildContext context) {
    final isDark = _viewModel.isDarkMode.value;
    bool twoFactor = _viewModel.twoFactorEnabled.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0C2421) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy & Security',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF133B36) : const Color(0xFFE6F7F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.password_rounded, color: Color(0xFF00A896)),
                ),
                title: Text(
                  'Change Password',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Send password reset email to your address',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                onTap: () {
                  final email = FirebaseAuth.instance.currentUser?.email;
                  if (email != null) {
                    FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                    Navigator.pop(ctx);
                    Get.snackbar(
                      'Reset Email Sent! 📩',
                      'Check your inbox at $email to reset password',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFF00A896),
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                    );
                  }
                },
              ),
              Divider(color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFF1F5F9)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: const Color(0xFF00A896),
                title: Text(
                  'Two-Factor Authentication (2FA)',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Require verification code on new sign-ins',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                value: twoFactor,
                onChanged: (val) {
                  setSheetState(() => twoFactor = val);
                  _viewModel.savePreferencesSettings(twoFactor: val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 5. Help & Support Sheet
  void _showHelpSheet(BuildContext context) {
    final isDark = _viewModel.isDarkMode.value;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0C2421) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Help & Support',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            _FaqItem(
              question: 'How are calories calculated?',
              answer: 'Calories are calculated based on your workout type, duration, and intensity using standard MET formulas.',
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _FaqItem(
              question: 'How do I edit my daily targets?',
              answer: 'Tap any goal under "Fitness Goals" on your profile screen to change your steps, calorie, or time targets.',
              isDark: isDark,
            ),
            const SizedBox(height: 10),
            _FaqItem(
              question: 'Need dedicated assistance?',
              answer: 'Submit a ticket directly to our support team and save your message to Firestore.',
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showContactSupportModal(context);
                      },
                      icon: const Icon(Icons.support_agent_rounded, size: 18),
                      label: const Text('In-App Ticket'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A896),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // Save record to Firestore as well
                        _viewModel.submitSupportTicket(
                          subject: 'Support Inquiry via Gmail',
                          message: 'User initiated contact to fittracksupport2@gmail.com',
                          category: 'General Question',
                        );
                        _launchEmailApp();
                      },
                      icon: const Icon(Icons.email_outlined, size: 18, color: Color(0xFF00A896)),
                      label: Text(
                        'Open Gmail/Mail',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 5b. Contact Support Form (Option 1: Firestore Database & Option 2: Direct Email App)
  void _showContactSupportModal(BuildContext context) {
    final isDark = _viewModel.isDarkMode.value;
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    String selectedCategory = 'General Question';
    bool isSubmitting = false;

    final categories = [
      'General Question',
      'Bug / Glitch',
      'Feature Request',
      'Account Issue',
      'Feedback',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0C2421) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A896).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.mark_email_unread_rounded,
                        color: Color(0xFF00A896),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contact Support',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'To: fittracksupport2@gmail.com',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF00A896),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Category',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF8BA6A1) : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF071917) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      dropdownColor: isDark ? const Color(0xFF0C2421) : Colors.white,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF00A896)),
                      items: categories.map((cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(
                            cat,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCategory = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Subject',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF8BA6A1) : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subjectController,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. Issue with workout tracking',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: isDark ? const Color(0xFF4A6B65) : const Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF071917) : const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your Message',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF8BA6A1) : const Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: messageController,
                  maxLines: 4,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Describe your issue or feedback in detail...',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: isDark ? const Color(0xFF4A6B65) : const Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF071917) : const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Option 1: Submit to Firestore
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final subj = subjectController.text.trim();
                            final msg = messageController.text.trim();

                            if (subj.isEmpty || msg.isEmpty) {
                              Get.snackbar(
                                'Missing Information',
                                'Please fill out both the subject and message fields.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 12,
                              );
                              return;
                            }

                            setModalState(() => isSubmitting = true);

                            final success = await _viewModel.submitSupportTicket(
                              subject: subj,
                              message: msg,
                              category: selectedCategory,
                            );

                            setModalState(() => isSubmitting = false);
                            if (ctx.mounted) Navigator.pop(ctx);

                            if (success) {
                              Get.snackbar(
                                'Ticket Submitted',
                                'Saved to Firestore (support_tickets) for fittracksupport2@gmail.com',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: const Color(0xFF00A896),
                                colorText: Colors.white,
                                icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
                                margin: const EdgeInsets.all(16),
                                borderRadius: 12,
                                duration: const Duration(seconds: 4),
                              );
                            } else {
                              Get.snackbar(
                                'Submission Failed',
                                'Could not save to database. Please check your connection.',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: const Color(0xFFEF4444),
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 12,
                              );
                            }
                          },
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.cloud_upload_rounded, size: 20),
                    label: Text(
                      'Submit Ticket to Firestore',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A896),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Option 2: Save to Firestore AND Open in Gmail / Email App
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final subj = subjectController.text.trim();
                      final msg = messageController.text.trim();
                      Navigator.pop(ctx);

                      // 1. Save to Firestore database first
                      _viewModel.submitSupportTicket(
                        subject: subj.isNotEmpty ? subj : 'Support Request via Gmail',
                        message: msg.isNotEmpty ? msg : 'Sent via Gmail to fittracksupport2@gmail.com',
                        category: selectedCategory,
                      );

                      // 2. Launch Gmail / Mail app
                      _launchEmailApp(
                        subject: subj.isNotEmpty ? '[$selectedCategory] $subj' : 'FitTrack Support Request',
                        body: msg.isNotEmpty ? msg : null,
                      );
                    },
                    icon: const Icon(Icons.mail_outline_rounded, size: 20, color: Color(0xFF00A896)),
                    label: Text(
                      'Send via Gmail / Email App',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF00A896), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method: Open device email app / Gmail (Web & Mobile supported) targeting fittracksupport2@gmail.com
  Future<void> _launchEmailApp({String? subject, String? body}) async {
    final user = FirebaseAuth.instance.currentUser;
    final cleanSubject = subject?.isNotEmpty == true ? subject! : 'FitTrack Support Request';
    final cleanBody = body?.isNotEmpty == true
        ? '$body\n\n---\nFitTrack User: ${user?.email ?? "Not logged in"}'
        : 'Hello FitTrack Support Team,\n\nI need help with:\n\n---\nFitTrack User: ${user?.email ?? "Not logged in"}';

    // 1. On Web Browser: open Gmail web compose targeting fittracksupport2@gmail.com in a new tab
    if (kIsWeb) {
      final gmailWebUri = Uri.parse(
        'https://mail.google.com/mail/?view=cm&fs=1&to=fittracksupport2@gmail.com&su=${Uri.encodeComponent(cleanSubject)}&body=${Uri.encodeComponent(cleanBody)}',
      );
      try {
        await launchUrl(gmailWebUri, mode: LaunchMode.externalApplication);
        return;
      } catch (_) {}
    }

    // 2. On Mobile (Android / iOS): launch native email app via mailto:
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'fittracksupport2@gmail.com',
      query: _encodeQueryParameters(<String, String>{
        'subject': cleanSubject,
        'body': cleanBody,
      }),
    );

    try {
      final launched = await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(emailLaunchUri);
      }
    } catch (e) {
      Get.snackbar(
        'Email Support',
        'Direct email: fittracksupport2@gmail.com',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  // 6. Interactive Rate Dialog
  void _showRateDialog(BuildContext context) {
    int rating = _viewModel.userRating.value;
    final feedbackController = TextEditingController();
    final isDark = _viewModel.isDarkMode.value;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: isDark ? const Color(0xFF0C2421) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: isDark ? const BorderSide(color: Color(0xFF1B4E47)) : BorderSide.none,
          ),
          title: Text(
            'Rate FitTrack ⭐',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'How is your fitness tracking experience so far?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starIndex = index + 1;
                    return IconButton(
                      onPressed: () => setDialogState(() => rating = starIndex),
                      icon: Icon(
                        starIndex <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: const Color(0xFFF59E0B),
                        size: 32,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feedbackController,
                  maxLines: 2,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Leave a brief review or feedback (optional)',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF143F3A) : const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Later',
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _viewModel.submitRating(
                  rating,
                  feedback: feedbackController.text.trim(),
                );
                Navigator.pop(ctx);
                Get.snackbar(
                  'Thank you! ⭐',
                  'Thank you for giving us $rating stars rating!',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: const Color(0xFF00A896),
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A896),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  // 7. Logout Confirmation
  void _showLogoutConfirmDialog(BuildContext context) {
    final isDark = _viewModel.isDarkMode.value;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF0C2421) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isDark ? const BorderSide(color: Color(0xFF1B4E47)) : BorderSide.none,
        ),
        title: Text(
          'Log Out',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'Are you sure you want to log out from FitTrack?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _viewModel.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final goal = _viewModel.dailyGoal.value;
      final userName = _viewModel.userName.value;
      final user = FirebaseAuth.instance.currentUser;
      final email = user?.email ?? 'sheheryar123@gmail.com';

      final nameParts = userName.split(' ');
      final initials = nameParts.length > 1
          ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
          : userName.isNotEmpty
              ? userName.substring(0, userName.length >= 2 ? 2 : 1).toUpperCase()
              : 'SH';

      final isDark = _viewModel.isDarkMode.value;

      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 8,
          bottom: 100,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Teal Gradient Hero Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F4D46),
                    Color(0xFF093732),
                    Color(0xFF062925),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF072C2A).withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Top Title & Settings Cog (Opens Edit Profile)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Profile',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.4,
                        ),
                      ),
                      InkWell(
                        onTap: () => _showEditProfileModal(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.settings_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Avatar & Info
                  Row(
                    children: [
                      // Avatar with Pro badge
                      GestureDetector(
                        onTap: () => _showEditProfileModal(context),
                        child: Stack(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2DD4BF),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF072C2A),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -2,
                              right: -2,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF7A00),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF0F4D46),
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Name, Email, Pro badge
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF99E2DA),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF7A00),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Pro Member · Since ${_viewModel.memberSince.value}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFFFB86C),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Divider
                  Divider(
                    color: Colors.white.withValues(alpha: 0.15),
                    height: 1,
                  ),
                  const SizedBox(height: 16),

                  // 3 Stats Strip (Interactive navigation & Real Firestore data)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        onTap: () => _viewModel.changeTab(1), // Switch to History
                        child: _HeroStat(
                          value: '${_viewModel.recentActivities.length}',
                          label: 'Workouts',
                        ),
                      ),
                      Container(
                        height: 24,
                        width: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      GestureDetector(
                        onTap: () {
                          final s = _viewModel.currentStreak.value;
                          Get.snackbar(
                            '🔥 $s-Day Streak!',
                            s > 0
                                ? 'You have completed workouts $s days in a row! Keep going!'
                                : 'Log a workout today to start your streak!',
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: const Color(0xFFFF7A00),
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(16),
                            borderRadius: 12,
                          );
                        },
                        child: _HeroStat(
                          value: '${_viewModel.currentStreak.value}d',
                          label: 'Streak',
                        ),
                      ),
                      Container(
                        height: 24,
                        width: 1,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      GestureDetector(
                        onTap: () => _viewModel.changeTab(2), // Switch to Progress
                        child: _HeroStat(
                          value: '${_viewModel.thisMonthWorkouts.value}',
                          label: 'This Month',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Section: Fitness Goals (Interactive editing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Fitness Goals',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Fitness Goals Container
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF10332F) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : const Color(0xFF0F172A).withValues(alpha: 0.03),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _ProfileMenuItem(
                    icon: Icons.directions_walk_rounded,
                    iconColor: const Color(0xFF00A896),
                    iconBgColor: isDark ? const Color(0xFF164842) : const Color(0xFFE6F7F5),
                    title: 'Daily Steps Goal',
                    subtitle: '${goal.targetSteps} steps',
                    isDark: isDark,
                    onTap: () => _showEditGoalDialog(
                      context,
                      'Daily Steps Goal',
                      '${goal.targetSteps}',
                      'steps',
                      (val) {
                        _viewModel.updateGoal(goal.copyWith(targetSteps: val));
                      },
                    ),
                  ),
                  _MenuDivider(isDark: isDark),
                  _ProfileMenuItem(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFFF7A00),
                    iconBgColor: isDark ? const Color(0xFF3D2312) : const Color(0xFFFFF4EB),
                    title: 'Daily Calorie Goal',
                    subtitle: '${goal.targetCalories} kcal',
                    isDark: isDark,
                    onTap: () => _showEditGoalDialog(
                      context,
                      'Daily Calorie Goal',
                      '${goal.targetCalories}',
                      'kcal',
                      (val) {
                        _viewModel.updateGoal(goal.copyWith(targetCalories: val));
                      },
                    ),
                  ),
                  _MenuDivider(isDark: isDark),
                  _ProfileMenuItem(
                    icon: Icons.bolt_rounded,
                    iconColor: const Color(0xFFA855F7),
                    iconBgColor: isDark ? const Color(0xFF2E1A47) : const Color(0xFFF3E8FF),
                    title: 'Weekly Workouts',
                    subtitle: '${goal.targetWorkouts} sessions',
                    isDark: isDark,
                    onTap: () => _showEditGoalDialog(
                      context,
                      'Weekly Workouts Target',
                      '${goal.targetWorkouts}',
                      'sessions',
                      (val) {
                        _viewModel.updateGoal(goal.copyWith(targetWorkouts: val));
                      },
                    ),
                  ),
                  _MenuDivider(isDark: isDark),
                  _ProfileMenuItem(
                    icon: Icons.timer_outlined,
                    iconColor: const Color(0xFF38BDF8),
                    iconBgColor: isDark ? const Color(0xFF10344C) : const Color(0xFFE0F2FE),
                    title: 'Active Minutes/Day',
                    subtitle: '${goal.targetDurationMinutes} min',
                    isDark: isDark,
                    onTap: () => _showEditGoalDialog(
                      context,
                      'Active Minutes/Day',
                      '${goal.targetDurationMinutes}',
                      'min',
                      (val) {
                        _viewModel.updateGoal(
                            goal.copyWith(targetDurationMinutes: val));
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 3. Section: App Settings & Preferences
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF10332F) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: isDark ? Border.all(color: const Color(0xFF1B4E47)) : null,
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withValues(alpha: 0.2)
                        : const Color(0xFF0F172A).withValues(alpha: 0.03),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Notifications
                  _ProfileMenuItem(
                    icon: Icons.notifications_none_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    iconBgColor: isDark ? const Color(0xFF382D12) : const Color(0xFFFEF3C7),
                    title: 'Notifications',
                    subtitle: (_viewModel.workoutReminders.value ||
                            _viewModel.goalAlerts.value ||
                            _viewModel.weeklyDigest.value)
                        ? 'Reminders & alerts enabled'
                        : 'Disabled',
                    isDark: isDark,
                    onTap: () => _showNotificationsSheet(context),
                  ),
                  _MenuDivider(isDark: isDark),
                  // Dark Mode (Interactive toggle)
                  InkWell(
                    onTap: () {
                      final newVal = !isDark;
                      _viewModel.toggleTheme(newVal);
                      Get.snackbar(
                        'Theme Mode',
                        newVal ? 'Dark theme enabled 🌙' : 'Light theme enabled ☀️',
                        snackPosition: SnackPosition.TOP,
                        backgroundColor: const Color(0xFF00A896),
                        colorText: Colors.white,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF382D12) : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.nightlight_round,
                              color: Color(0xFFF59E0B),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dark Mode',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isDark ? 'Enabled' : 'Disabled',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: isDark,
                            activeThumbColor: const Color(0xFF00A896),
                            onChanged: (val) {
                              _viewModel.toggleTheme(val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  _MenuDivider(isDark: isDark),
                  // Fitness Goals
                  _ProfileMenuItem(
                    icon: Icons.track_changes_rounded,
                    iconColor: const Color(0xFFFB7185),
                    iconBgColor: isDark ? const Color(0xFF3B1520) : const Color(0xFFFFE4E6),
                    title: 'Fitness Goals',
                    subtitle: 'Edit your daily targets',
                    isDark: isDark,
                    onTap: () => _showEditGoalDialog(
                      context,
                      'Daily Steps Target',
                      '${goal.targetSteps}',
                      'steps',
                      (val) {
                        _viewModel.dailyGoal.value = goal.copyWith(targetSteps: val);
                      },
                    ),
                  ),
                  _MenuDivider(isDark: isDark),
                  // Privacy & Security
                  _ProfileMenuItem(
                    icon: Icons.lock_outline_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    iconBgColor: isDark ? const Color(0xFF382D12) : const Color(0xFFFEF3C7),
                    title: 'Privacy & Security',
                    subtitle: 'Password, 2FA',
                    isDark: isDark,
                    onTap: () => _showPrivacySheet(context),
                  ),
                  _MenuDivider(isDark: isDark),
                  // Help & Support
                  _ProfileMenuItem(
                    icon: Icons.help_outline_rounded,
                    iconColor: const Color(0xFFFB7185),
                    iconBgColor: isDark ? const Color(0xFF3B1520) : const Color(0xFFFFE4E6),
                    title: 'Help & Support',
                    subtitle: 'FAQ, contact us',
                    isDark: isDark,
                    onTap: () => _showHelpSheet(context),
                  ),
                  _MenuDivider(isDark: isDark),
                  // Rate FitTrack
                  _ProfileMenuItem(
                    icon: Icons.star_border_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    iconBgColor: isDark ? const Color(0xFF382D12) : const Color(0xFFFEF3C7),
                    title: 'Rate FitTrack',
                    subtitle: 'Leave us a review',
                    isDark: isDark,
                    onTap: () => _showRateDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 4. Log Out Button (Working with confirmation)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _showLogoutConfirmDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF3B1520) : const Color(0xFFFFF1F2),
                  foregroundColor: const Color(0xFFFB7185),
                  elevation: 0,
                  side: BorderSide(
                    color: isDark ? const Color(0xFF5C1D2E) : const Color(0xFFFFE4E6),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: Color(0xFFFB7185),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Log Out',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFB7185),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF99E2DA),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDark;

  const _ProfileMenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFFCBD5E1),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuDivider extends StatelessWidget {
  final bool isDark;
  const _MenuDivider({this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 68,
      endIndent: 16,
      color: isDark ? const Color(0xFF163E39) : const Color(0xFFF1F5F9),
    );
  }
}

class _FaqItem extends StatelessWidget {
  final String question;
  final String answer;
  final bool isDark;

  const _FaqItem({
    required this.question,
    required this.answer,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
