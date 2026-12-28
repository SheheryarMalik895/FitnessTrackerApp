import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../data/models/activity_model.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class AddActivityBottomSheet extends StatefulWidget {
  final Function(ActivityModel) onAdd;

  const AddActivityBottomSheet({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddActivityBottomSheet> createState() => _AddActivityBottomSheetState();
}

class _ExerciseOption {
  final ActivityType type;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _ExerciseOption({
    required this.type,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}

class _AddActivityBottomSheetState extends State<AddActivityBottomSheet> {
  final DashboardViewModel _viewModel = Get.find<DashboardViewModel>();
  ActivityType _selectedType = ActivityType.walking;
  final _minutesController = TextEditingController(text: '45');
  final _secondsController = TextEditingController(text: '0');
  final _caloriesController = TextEditingController(text: '380');
  final _stepsController = TextEditingController(text: '5200');
  final _notesController = TextEditingController();
  String? _durationError;

  final List<_ExerciseOption> _exercises = const [
    _ExerciseOption(
      type: ActivityType.running,
      label: 'Running',
      icon: Icons.directions_run_rounded,
      iconColor: Color(0xFFFF7A00),
      bgColor: Color(0xFFFFF4EB),
    ),
    _ExerciseOption(
      type: ActivityType.cycling,
      label: 'Cycling',
      icon: Icons.directions_bike_rounded,
      iconColor: Color(0xFF0284C7),
      bgColor: Color(0xFFE0F2FE),
    ),
    _ExerciseOption(
      type: ActivityType.swimming,
      label: 'Swimming',
      icon: Icons.pool_rounded,
      iconColor: Color(0xFF06B6D4),
      bgColor: Color(0xFFE0F7FA),
    ),
    _ExerciseOption(
      type: ActivityType.gym,
      label: 'Weight\nTraining',
      icon: Icons.fitness_center_rounded,
      iconColor: Color(0xFFF59E0B),
      bgColor: Color(0xFFFEF3C7),
    ),
    _ExerciseOption(
      type: ActivityType.yoga,
      label: 'Yoga',
      icon: Icons.self_improvement_rounded,
      iconColor: Color(0xFF0D9488),
      bgColor: Color(0xFFCCFBF1),
    ),
    _ExerciseOption(
      type: ActivityType.walking,
      label: 'Walking',
      icon: Icons.directions_walk_rounded,
      iconColor: Color(0xFFFF7A00),
      bgColor: Color(0xFFFFF4EB),
    ),
    _ExerciseOption(
      type: ActivityType.hiit,
      label: 'HIIT',
      icon: Icons.bolt_rounded,
      iconColor: Color(0xFFEA580C),
      bgColor: Color(0xFFFFEDD5),
    ),
    _ExerciseOption(
      type: ActivityType.jumpRope,
      label: 'Jump Rope',
      icon: Icons.all_inclusive_rounded,
      iconColor: Color(0xFF6366F1),
      bgColor: Color(0xFFEEF2FF),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _minutesController.addListener(_onDurationChanged);
    _secondsController.addListener(_onDurationChanged);
    _recalculateMetrics();
  }

  void _onDurationChanged() {
    if (_durationError != null) setState(() => _durationError = null);
    _recalculateMetrics();
  }

  double _getCaloriesPerMinute(ActivityType type) {
    switch (type) {
      case ActivityType.running:
        return 11.5;
      case ActivityType.cycling:
        return 8.5;
      case ActivityType.swimming:
        return 9.5;
      case ActivityType.gym:
        return 6.5;
      case ActivityType.yoga:
        return 4.0;
      case ActivityType.walking:
        return 5.2;
      case ActivityType.hiit:
        return 12.0;
      case ActivityType.jumpRope:
        return 11.0;
    }
  }

  int _getStepsPerMinute(ActivityType type) {
    switch (type) {
      case ActivityType.running:
        return 150;
      case ActivityType.walking:
        return 115;
      case ActivityType.hiit:
        return 60;
      case ActivityType.jumpRope:
        return 130;
      default:
        return 0;
    }
  }

  void _recalculateMetrics() {
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;
    final totalMinutes = minutes + (seconds / 60.0);

    _caloriesController.text =
        '${(totalMinutes * _getCaloriesPerMinute(_selectedType)).round()}';
    _stepsController.text =
        '${(totalMinutes * _getStepsPerMinute(_selectedType)).round()}';
  }

  @override
  void dispose() {
    _minutesController.removeListener(_onDurationChanged);
    _secondsController.removeListener(_onDurationChanged);
    _minutesController.dispose();
    _secondsController.dispose();
    _caloriesController.dispose();
    _stepsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onTypeSelected(ActivityType type) {
    setState(() {
      _selectedType = type;
    });
    _recalculateMetrics();
  }

  void _submit() {
    final totalSeconds = (int.tryParse(_minutesController.text) ?? 0) * 60 +
        (int.tryParse(_secondsController.text) ?? 0);
    if (totalSeconds == 0) {
      setState(() => _durationError = 'Please enter how long you trained');
      return;
    }
    if (totalSeconds > 24 * 60 * 60) {
      setState(() => _durationError = 'A workout cannot be longer than 24 hours');
      return;
    }

    // Workouts are stored in whole minutes; a very short one counts as 1.
    final minutes = math.max(1, (totalSeconds / 60).round());
    final calories = int.tryParse(_caloriesController.text) ?? 0;
    final steps = int.tryParse(_stepsController.text) ?? 0;
    final notes = _notesController.text.trim();

    final selectedExercise = _exercises.firstWhere(
      (e) => e.type == _selectedType,
      orElse: () => _exercises[0],
    );

    final cleanTitle = selectedExercise.label.replaceAll('\n', ' ');

    final activity = ActivityModel(
      id: 'act_${DateTime.now().millisecondsSinceEpoch}',
      title: cleanTitle,
      type: _selectedType,
      durationMinutes: minutes,
      caloriesBurned: calories,
      steps: steps > 0 ? steps : null,
      notes: notes.isNotEmpty ? notes : null,
      timestamp: DateTime.now(),
      timeLabel: '$minutes min · Just now',
    );

    // Not Get.back(): while a snackbar is open it would close only that, and a
    // second tap on the button would log the workout twice.
    Navigator.of(context).pop();
    widget.onAdd(activity);

    Get.snackbar(
      'Workout Logged! 🎉',
      '$cleanTitle ($calories kcal) has been added to your history.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF00A896),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = _viewModel.isDarkMode.value;
      final formattedDate = DateFormat('EEEE, MMM d').format(DateTime.now());
      final selectedExercise = _exercises.firstWhere(
        (e) => e.type == _selectedType,
        orElse: () => _exercises[0],
      );
      final cleanSelectedTitle = selectedExercise.label.replaceAll('\n', ' ');

      return Container(
        height: MediaQuery.of(context).size.height * 0.88,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0A2421) : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          border: isDark ? Border.all(color: const Color(0xFF1B4E47), width: 1) : null,
        ),
        child: Padding(
          // Keep the fields above the keyboard.
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            children: [
              // Top Drag Handle & Close Header
              Padding(
                padding: const EdgeInsets.only(top: 12, left: 20, right: 20, bottom: 8),
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF133B36) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 16,
                              color: isDark ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Log Activity',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              formattedDate,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(
                height: 1,
                color: isDark ? const Color(0xFF163E39) : const Color(0xFFF1F5F9),
              ),

              // Scrollable Form Body
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  children: [
                    // SECTION 1: EXERCISE TYPE
                    Text(
                      'EXERCISE TYPE',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 4x2 Exercise Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: _exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = _exercises[index];
                        final isSelected = _selectedType == exercise.type;

                        return GestureDetector(
                          onTap: () => _onTypeSelected(exercise.type),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark ? exercise.iconColor.withValues(alpha: 0.25) : exercise.bgColor)
                                  : (isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? exercise.iconColor
                                    : (isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0)),
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: exercise.iconColor.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? exercise.iconColor.withValues(alpha: 0.2)
                                        : exercise.bgColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    exercise.icon,
                                    size: 20,
                                    color: exercise.iconColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  exercise.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? (isDark ? Colors.white : const Color(0xFF0F172A))
                                        : (isDark ? const Color(0xFF99E2DA) : const Color(0xFF64748B)),
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // Selected Indicator Pill Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? selectedExercise.iconColor.withValues(alpha: 0.18)
                            : selectedExercise.bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedExercise.iconColor.withValues(alpha: isDark ? 0.5 : 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: selectedExercise.iconColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$cleanSelectedTitle selected',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: selectedExercise.iconColor,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // SECTION 2: ACTIVITY DETAILS
                    Text(
                      'ACTIVITY DETAILS',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Duration (Minutes & Seconds)
                    Text(
                      'Duration',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        // Minutes Input Box
                        Expanded(
                          child: _InputFieldWithSuffix(
                            controller: _minutesController,
                            suffix: 'min',
                            hint: '45',
                            maxDigits: 4,
                            keyboardType: TextInputType.number,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Seconds Input Box
                        Expanded(
                          child: _InputFieldWithSuffix(
                            controller: _secondsController,
                            suffix: 'sec',
                            hint: '0',
                            maxDigits: 2,
                            keyboardType: TextInputType.number,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),

                    if (_durationError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          _durationError!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Calories Burned
                    Text(
                      'Calories Burned',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _InputFieldWithPrefixSuffix(
                      controller: _caloriesController,
                      prefixIcon: Icons.local_fire_department_rounded,
                      prefixColor: const Color(0xFFFF7A00),
                      suffix: 'kcal',
                      hint: '380',
                      keyboardType: TextInputType.number,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 16),

                    // Steps (optional)
                    Text(
                      'Steps (optional)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _InputFieldWithPrefixSuffix(
                      controller: _stepsController,
                      prefixIcon: Icons.directions_walk_rounded,
                      prefixColor: const Color(0xFF00A896),
                      suffix: 'steps',
                      hint: '5200',
                      keyboardType: TextInputType.number,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 16),

                    // Notes (optional)
                    Text(
                      'Notes (optional)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      child: TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'How did it feel? Any personal bests?',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                          ),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Log Workout Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A896),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Log Workout',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _InputFieldWithSuffix extends StatelessWidget {
  final TextEditingController controller;
  final String suffix;
  final String hint;
  final TextInputType keyboardType;
  final int maxDigits;
  final bool isDark;

  const _InputFieldWithSuffix({
    required this.controller,
    required this.suffix,
    required this.hint,
    required this.keyboardType,
    required this.maxDigits,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(maxDigits),
              ],
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          Text(
            suffix,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputFieldWithPrefixSuffix extends StatelessWidget {
  final TextEditingController controller;
  final IconData prefixIcon;
  final Color prefixColor;
  final String suffix;
  final String hint;
  final TextInputType keyboardType;
  final bool isDark;

  const _InputFieldWithPrefixSuffix({
    required this.controller,
    required this.prefixIcon,
    required this.prefixColor,
    required this.suffix,
    required this.hint,
    required this.keyboardType,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF1B4E47) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Icon(
            prefixIcon,
            size: 18,
            color: prefixColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF10332F) : const Color(0xFFF8FAFC),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          Text(
            suffix,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF5B8A84) : const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
