import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/history_controller.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: Colors.black,
                    ),
                    const CustomText(
                      'AI Meetings',
                      style: TextStyle(
                        fontSize: 20,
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
                child: Padding(
                  padding:
                      AppUtils.screenPadding(context).copyWith(bottom: 24),
                  child: Obx(
                    () => ListView.separated(
                      itemCount: controller.items.length,
                      separatorBuilder:
                          (BuildContext context, int index) =>
                              const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final HistoryItem item = controller.items[index];
                        return _HistoryTile(item: item);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryItem item;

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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _iconBackground(item.typeIndex),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _iconData(item.typeIndex),
              color: const Color(0xFF7B61FF),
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
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                CustomText(
                  item.subtitle,
                  style: const TextStyle(
                    fontSize: 13,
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
              CustomText(
                item.timeAgo,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 8),
              const Icon(
                Icons.more_vert_rounded,
                color: Color(0xFF9CA3AF),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

