import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/step_progress_bar.dart';
import '../../data/repositories/profile_repository.dart';
import 'steps/step1_personal.dart';
import 'steps/step2_summary.dart';
import 'steps/step3_experience.dart';
import 'steps/step4_projects.dart';
import 'steps/step4_education.dart';
import 'steps/step5_skills.dart';
import 'steps/step6_certifications.dart';
import 'steps/step7_achievements.dart';
import 'steps/step8_extras.dart';

class WizardScreen extends StatefulWidget {
  final int initialStep;
  const WizardScreen({super.key, this.initialStep = 1});

  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  late PageController _pageController;
  late int _currentStep;
  final _step1FormKey = GlobalKey<FormState>();

  final List<Map<String, String>> _stepMetadata = [
    {'title': 'Personal Information 👤', 'helper': 'Tell us your basic details & contact info'},
    {'title': 'Professional Summary 📝', 'helper': 'Highlight your core background in 2–3 sentences'},
    {'title': 'Work Experience 💼', 'helper': 'Add your past jobs & key accomplishments'},
    {'title': 'Projects & Portfolio 🚀', 'helper': 'Highlight key projects, apps or repositories'},
    {'title': 'Education 🎓', 'helper': 'Tell us about your degrees & school history'},
    {'title': 'Skills & Expertise ⚡', 'helper': 'Add relevant technical & soft skills'},
    {'title': 'Certifications 📜', 'helper': 'Add professional certificates or credentials'},
    {'title': 'Achievements & Awards 🏆', 'helper': 'Highlight your honors or competitions won'},
    {'title': 'Extras & Interests 🎯', 'helper': 'Languages & personal hobbies'},
  ];

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep.clamp(1, 9);
    _pageController = PageController(initialPage: _currentStep - 1);
  }

  void _nextStep() {
    if (_currentStep == 1) {
      if (!(_step1FormKey.currentState?.validate() ?? false)) return;
    }

    if (_currentStep < 9) {
      _pageController.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
    } else {
      _showFinishDialog();
    }
  }

  void _previousStep() {
    if (_currentStep > 1) {
      _pageController.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
    } else {
      context.pop();
    }
  }

  void _showFinishDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 All Set!', style: AppTypography.titleLarge(isDark: isDark)),
        content: Text(
          "Your information is saved forever. You'll never type it again when creating new resumes!",
          style: AppTypography.bodyMedium(isDark: isDark),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondaryGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context);
                context.go('/create-resume');
              },
              child: Text('Create My First Resume ✨', style: AppTypography.buttonText(color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meta = _stepMetadata[_currentStep - 1];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _previousStep,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: StepProgressBar(
                currentStep: _currentStep,
                totalSteps: 9,
                title: meta['title']!,
                helperText: meta['helper']!,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (idx) => setState(() => _currentStep = idx + 1),
                children: [
                  SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20), child: Step1Personal(formKey: _step1FormKey)),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step2Summary()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step3Experience()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step4Projects()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step4Education()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step5Skills()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step6Certifications()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step7Achievements()),
                  const SingleChildScrollView(padding: EdgeInsets.symmetric(horizontal: 20), child: Step8Extras()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  if (_currentStep > 1) ...[
                    Expanded(
                      flex: 1,
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _previousStep,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Back'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _currentStep == 9 ? 'Finish & Save 🎉' : 'Next Step',
                      onPressed: _nextStep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
