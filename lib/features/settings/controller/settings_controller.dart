import 'dart:io';

import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/base/export.dart';

class SettingsController extends BaseController {
  Future<void> openUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.inAppWebView)) {
        Get.snackbar('Error', 'Could not launch $urlString');
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred: $e');
    }
  }

  Future<void> rateUs() async {
    final String appId =
        Platform.isAndroid
            ? 'com.ai.meeting.notes.app' // Replace with real package name
            : '123456789'; // Replace with real iOS app ID
    final Uri url = Uri.parse(
      Platform.isAndroid
          ? "market://details?id=$appId"
          : "https://apps.apple.com/app/id$appId",
    );

    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Fallback to browser if store app not found
        final Uri webUrl = Uri.parse(
          Platform.isAndroid
              ? "https://play.google.com/store/apps/details?id=$appId"
              : "https://apps.apple.com/app/id$appId",
        );
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not open store: $e');
    }
  }

  Future<void> shareApp() async {
    const String shareText =
        'Check out AI Meeting Notes! It helps me summarize all my meetings perfectly. Download it here: https://yourapp.link';
    try {
      await Share.share(shareText);
    } catch (e) {
      Get.snackbar('Error', 'Could not share: $e');
    }
  }

  Future<void> moreApps() async {
    String link = Platform.isAndroid
      ? "https://play.google.com/store/apps/developer?id=Solinovation%20IT%20Solution"
      : "https://apps.apple.com/us/developer/forpartum-llc/id1741476086";
     await openUrl(link);
  }
}

