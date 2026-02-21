import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

class HistoryItem {
  final String title;
  final String subtitle;
  final String timeAgo;
  final int typeIndex;

  HistoryItem({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.typeIndex,
  });
}

class HistoryController extends BaseController {
  final RxList<HistoryItem> items = <HistoryItem>[
    HistoryItem(
      title: 'Weekly Product Sync',
      subtitle: 'Discussed the new Dashboard',
      timeAgo: '45 min ago',
      typeIndex: 0,
    ),
    HistoryItem(
      title: 'AI Trend 2024 An...',
      subtitle: 'Discussed the new Dashboard',
      timeAgo: '45 min ago',
      typeIndex: 1,
    ),
    HistoryItem(
      title: 'Quarterly Budget Revi...',
      subtitle: 'Discussed the new Dashboard',
      timeAgo: '45 min ago',
      typeIndex: 2,
    ),
    HistoryItem(
      title: 'Weekly Product Personal',
      subtitle: 'Discussed the new Dashboard',
      timeAgo: '45 min ago',
      typeIndex: 0,
    ),
    HistoryItem(
      title: 'One - on One Sarah',
      subtitle: 'Cararrer Development goals',
      timeAgo: '45 min ago',
      typeIndex: 3,
    ),
  ].obs;
}

