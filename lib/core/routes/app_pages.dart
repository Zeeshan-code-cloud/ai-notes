import 'package:get/get.dart';
import 'package:ai_meeting_notes/features/bottom_nav/export.dart';
import 'package:ai_meeting_notes/features/onboarding/export.dart';
import 'package:ai_meeting_notes/features/upload_file/export.dart';
import 'package:ai_meeting_notes/features/paste_text/export.dart';
import 'package:ai_meeting_notes/features/youtube_notes/export.dart';
import 'package:ai_meeting_notes/features/audio_note/export.dart';
import 'package:ai_meeting_notes/features/splash/export.dart';
import 'package:ai_meeting_notes/features/subscription/export.dart';

import 'app_routes.dart';

class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<SplashController>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage<OnboardingController>(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage<BottomNavController>(
      name: AppRoutes.bottomNav,
      page: () => const BottomNavView(),
      binding: BottomNavBindings(),
    ),
    GetPage<UploadFileController>(
      name: AppRoutes.uploadFile,
      page: () => const UploadFileView(),
      binding: UploadFileBinding(),
    ),
    GetPage<YoutubeNotesController>(
      name: AppRoutes.youtubeNotes,
      page: () => const YoutubeNotesView(),
      binding: YoutubeNotesBinding(),
    ),
    GetPage<PasteTextController>(
      name: AppRoutes.pasteText,
      page: () => const PasteTextView(),
      binding: PasteTextBinding(),
    ),
    GetPage<AudioNoteController>(
      name: AppRoutes.audioNote,
      page: () => const AudioNoteView(),
      binding: AudioNoteBinding(),
    ),
    GetPage<SubscriptionController>(
      name: AppRoutes.subscription,
      page: () => const SubscriptionView(),
      binding: SubscriptionBinding(),
    ),
  ];
}
