import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ai_meeting_notes/utils/export.dart';
import 'package:ai_meeting_notes/widgets/export.dart';

import '../controller/bottom_nav_controller.dart';

class BottomNavView extends GetView<BottomNavController> {
  const BottomNavView({super.key});

  static final List<Widget> _tabs = <Widget>[
    const _TabPage(title: 'Dashboard'),
    const _TabPage(title: 'Meetings'),
    const _TabPage(title: 'Notes'),
    const _TabPage(title: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => _tabs[controller.selectedIndex.value],
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          currentIndex: controller.selectedIndex.value,
          onTap: controller.changeTab,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.video_call_outlined),
              label: 'Meetings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notes_outlined),
              label: 'Notes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPage extends StatelessWidget {
  final String title;

  const _TabPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppUtils.screenPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomText(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const CustomText(
              'Content coming soon.',
            ),
          ],
        ),
      ),
    );
  }
}
