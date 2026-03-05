import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/history_controller.dart';
import '../models/meeting_history_model.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    // Refresh history when the view is built
    controller.refreshHistory();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFE6DFFF), Color(0xFFF7D9F5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: AppUtils.screenPadding(context).copyWith(top: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const CustomText(
                      'AI Meetings',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 20),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value && controller.items.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF8B5CF6),
                      ),
                    );
                  }

                  if (controller.items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 80,
                              color: const Color(
                                0xFF8B5CF6,
                              ).withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 24),
                            const CustomText(
                              'No history created yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const CustomText(
                              'Start recording meetings to see your history here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: controller.items.length,
                    padding: const EdgeInsets.symmetric(horizontal: 08),
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final MeetingHistoryModel item = controller.items[index];
                      return _HistoryTile(item: item);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final MeetingHistoryModel item;

  const _HistoryTile({required this.item});

  Color _iconBackground(int typeIndex) {
    switch (typeIndex) {
      case 0:
        return const Color(0xFFF0EBFF);
      case 1:
        return const Color(0xFFFFE7F5);
      case 2:
        return const Color(0xFFFFF3E7);
      case 3:
        return const Color(0xFFE7F4FF);
      default:
        return const Color(0xFFF0EBFF);
    }
  }

  IconData _iconData(int typeIndex) {
    switch (typeIndex) {
      case 0:
        return Icons.mic_rounded;
      case 1:
        return Icons.play_circle_fill_rounded;
      case 2:
        return Icons.insert_drive_file_rounded;
      case 3:
        return Icons.cloud_upload_rounded;
      default:
        return Icons.mic_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HistoryController>();
    final typeIndex = controller.getTypeIndex(item.type);

    return InkWell(
      onTap: () => controller.openMeeting(item),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _iconBackground(typeIndex),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconData(typeIndex),
                color: const Color(0xFF8B5CF6),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  CustomText(
                    controller.getSubtitle(item.summary),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _HistoryMenuButton(item: item),
                const SizedBox(height: 4),
                CustomText(
                  controller.getRelativeTime(item.createdAt),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryMenuButton extends StatelessWidget {
  final MeetingHistoryModel item;

  const _HistoryMenuButton({required this.item});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HistoryController>();

    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'open') {
          controller.openMeeting(item);
        } else if (value == 'share') {
          controller.shareMeeting(item);
        } else if (value == 'delete') {
          controller.deleteMeeting(item.id);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'open', child: Text('Open')),
        const PopupMenuItem(value: 'share', child: Text('Share')),
        const PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
      child: const Icon(Icons.more_vert, color: Color(0xFF9CA3AF), size: 20),
    );
  }
}
