import '../../../utils/export.dart';

class OnboardingModel {
  String imagePath;
  String title;
  String description;

  OnboardingModel({
    required this.imagePath,
    required this.title,
    required this.description,
  });
}

List<OnboardingModel> onBoardingList = [
  OnboardingModel(
    imagePath: AppAssets.onboarding1,
    title: 'Smart & Organized Notes',
    description: 'All your meetings saved, searchable,\nand neatly organized.',
  ),
  OnboardingModel(
    imagePath: AppAssets.onboarding2,
    title: 'Capture Every Meeting',
    description: 'Record meetings and never miss\nimportant discussions again.',
  ),
];
