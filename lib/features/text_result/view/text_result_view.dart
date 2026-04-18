import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/text_result_controller.dart';
import '../../summary_player/export.dart';
import '../../history/models/meeting_history_model.dart';
import '../../bottom_nav/bottom_nav_view.dart';
import '../../bottom_nav/bottom_nav_bindings.dart';

class TextResultView extends GetView<TextResultController> {
  final String originalText;
  final String? initialSummary;
  final String? initialTitle;
  final MeetingType type;
  final bool fromHistory;
  final List<String>? insights;

  const TextResultView({
    super.key,
    required this.originalText,
    this.initialSummary,
    this.initialTitle,
    this.type = MeetingType.generated,
    this.fromHistory = false,
    this.insights,
  });

  void _handleBack() {
    if (controller.summary.value.isNotEmpty) {
      Get.offAll(() => const BottomNavView(), binding: BottomNavBindings());
    } else {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    controller.setInitialData(
      transcript: originalText,
      summary: initialSummary,
      title: initialTitle,
      type: type,
      fromHistory: fromHistory,
      insights: insights,
    );

    return DefaultTabController(
      length: fromHistory ? 2 : 1,
      child: PopScope(
        canPop: false,
        onPopInvoked: (bool didPop) {
          if (didPop) return;
          _handleBack();
        },
        child: Scaffold(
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
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: SafeArea(
                child: Padding(
                  padding: AppUtils.screenPadding(context).copyWith(top: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Obx(() {
                      final int summaryTabIndex = fromHistory ? 1 : 0;
                      final bool isSummarySelected =
                          controller.selectedTab.value == summaryTabIndex;
                      return CustomAppBar(
                        title: 'Meeting Summary',
                        onBack: _handleBack,
                        trailing: isSummarySelected ? _ResultMenuButton() : null,
                      );
                    }),
                      const SizedBox(height: 16),
                      if (fromHistory) ...[
                        TabBar(
                          dividerColor: Colors.transparent,
                          indicatorColor: const Color(0xFF8B5CF6),
                          labelColor: const Color(0xFF8B5CF6),
                          unselectedLabelColor: const Color(0xFF6B7280),
                          labelStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          onTap: controller.onTabChanged,
                          tabs: const [
                            Tab(text: 'Transcript'),
                            Tab(text: 'Summary'),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      Expanded(
                        child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            if (fromHistory)
                              SelectionArea(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      const _SummaryHeaderCard(),
                                      const SizedBox(height: 16),
                                      _TranscriptCard(text: originalText),
                                    ],
                                  ),
                                ),
                              ),
                             Obx(() {
                              if (controller.isSummarizing.value ||
                                  controller.isTranslating.value) {
                                return const _AISummarizingView();
                              }
                              if (controller.summary.value.isEmpty) {
                                return const Center(
                                  child: CustomText(
                                    'Switch to this tab to generate summary',
                                    style: TextStyle(color: Color(0xFF6B7280)),
                                  ),
                                );
                              }
                              return SelectionArea(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      const _KeyInsightsCard(),
                                      const SizedBox(height: 16),
                                      Obx(
                                        () => _SummaryContentCard(
                                          text: controller.summary.value,
                                          isEditing: controller.isEditing.value,
                                          editController:
                                              controller.summaryEditController,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        final int summaryTabIndex = fromHistory ? 1 : 0;
                        if (controller.isShowingTranslated.value &&
                            controller.selectedTab.value == summaryTabIndex) {
                          return _TranslateStatusButton(
                            label: 'Show Original',
                            onPressed: controller.toggleLanguage,
                            icon: Icons.language_rounded,
                          );
                        }
                        if (!controller.isShowingTranslated.value &&
                            controller.translatedSummary.value.isNotEmpty &&
                            controller.selectedTab.value == summaryTabIndex) {
                          return _TranslateStatusButton(
                            label: 'Show Translated (${controller.lastTranslatedLanguage.value})',
                            onPressed: controller.toggleLanguage,
                            icon: Icons.translate_rounded,
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                      _ChatButton(controller: controller),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TranslateStatusButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  const _TranslateStatusButton({
    required this.label,
    required this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFFF973D1)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryContentCard extends StatelessWidget {
  final String text;
  final bool isEditing;
  final TextEditingController editController;

  const _SummaryContentCard({
    required this.text,
    required this.isEditing,
    required this.editController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isEditing
          ? TextField(
              controller: editController,
              maxLines: null,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4B5563),
                height: 1.5,
              ),
              decoration: const InputDecoration(border: InputBorder.none),
            )
          : CustomText(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF4B5563),
                height: 1.5,
              ),
            ),
    );
  }
}

class _ChatButton extends StatelessWidget {
  final TextResultController controller;

  const _ChatButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5EBFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'PRO TIP',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B5CF6),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const CustomText(
                  'Chat with AI about this summary...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => controller.summary.value.isEmpty ?
                Get.snackbar("PLease Wait", "Summary is being generated")
                :controller.goToChat(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFFF973D1)],
                ),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _ResultMenuAction {
  translate,
  editSummary,
  listenSummary,
  exportPdf,
 }

class _ResultMenuButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ResultMenuAction>(
      padding: EdgeInsets.zero,
      offset: const Offset(0, 36),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (_ResultMenuAction action) {
        if (action == _ResultMenuAction.translate) {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (BuildContext context) => const _TranslationSheet(),
          );
        } else if (action == _ResultMenuAction.listenSummary) {
          final summary = Get.find<TextResultController>().summary.value;
          if (summary.isNotEmpty) {
            Get.to(
              () => const SummaryPlayerView(),
              binding: SummaryPlayerBinding(),
              arguments: summary,
            );
          } else {
            Get.snackbar('Warning', 'Summary is not ready yet.');
          }
        } else if (action == _ResultMenuAction.editSummary) {
          Get.find<TextResultController>().toggleEditMode();
        } else if (action == _ResultMenuAction.exportPdf) {
          Get.find<TextResultController>().exportToPdf();
        }
      },
      itemBuilder: (BuildContext context) =>
          <PopupMenuEntry<_ResultMenuAction>>[
            _ResultMenuItem(
              action: _ResultMenuAction.translate,
              iconPath: AppAssets.menuTranslate,
              label: 'Translate',
            ),
            _ResultMenuItem(
              action: _ResultMenuAction.editSummary,
              iconPath: AppAssets.menuEditSummary,
              label: 'Edit Summary',
            ),
            _ResultMenuItem(
              action: _ResultMenuAction.listenSummary,
              iconPath: AppAssets.menuListenSummary,
              label: 'Listen Summary',
            ),
            _ResultMenuItem(
              action: _ResultMenuAction.exportPdf,
              iconPath: AppAssets.menuExportPdf,
              label: 'Export PDF',
            ),
          ],
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.black),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.more_horiz, size: 18, color: AppColors.black),
      ),
    );
  }
}

class _TranslationSheet extends StatefulWidget {
  const _TranslationSheet();

  @override
  State<_TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<_TranslationSheet> {
  int selectedIndex = 0;

  static const List<_Language> _languages = <_Language>[
    _Language('Arabic', 'AR', '🇦🇪'),
    _Language('Spanish', 'ES', '🇪🇸'),
    _Language('French', 'FR', '🇫🇷'),
    _Language('German', 'DE', '🇩🇪'),
    _Language('Hindi', 'HI', '🇮🇳'),
    _Language('Korean', 'KO', '🇰🇷'),
    _Language('Vietnamese', 'VI', '🇻🇳'),
  ];

  @override
  Widget build(BuildContext context) {
    final double sheetHeight = MediaQuery.of(context).size.height * 0.55;

    return Container(
      height: sheetHeight,
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 52,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (BuildContext context, int index) {
                final _Language language = _languages[index];
                final bool isSelected = index == selectedIndex;

                return _LanguageTile(
                  language: language,
                  selected: isSelected,
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                );
              },
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 8),
              itemCount: _languages.length,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: CustomButton(
              borderRadius: 15,
              label: 'Translate Summary',
              onPressed: () {
                final language = _languages[selectedIndex];
                Get.find<TextResultController>().translateSummary(
                  language.name,
                );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Language {
  final String name;
  final String code;
  final String flag;

  const _Language(this.name, this.code, this.flag);
}

class _LanguageTile extends StatelessWidget {
  final _Language language;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = const Color(0xFFF973D1);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF5EBFF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Center(
                child: Text(
                  language.flag,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomText(
                language.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? accent : const Color(0xFFD1D5DB),
                  width: 2,
                ),
                color: selected ? accent : Colors.transparent,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultMenuItem extends PopupMenuEntry<_ResultMenuAction> {
  final _ResultMenuAction action;
  final String iconPath;
  final String label;
  final bool isDestructive;

  const _ResultMenuItem({
    required this.action,
    required this.iconPath,
    required this.label,
    this.isDestructive = false,
  });

  @override
  double get height => kMinInteractiveDimension;

  @override
  bool represents(Object? value) => value == action;

  @override
  State<_ResultMenuItem> createState() => _ResultMenuItemState();
}

class _ResultMenuItemState extends State<_ResultMenuItem> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop<_ResultMenuAction>(context, widget.action);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            SvgPicture.asset(widget.iconPath, width: 18, height: 18),
            const SizedBox(width: 12),
            CustomText(
              widget.label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryHeaderCard extends StatelessWidget {
  const _SummaryHeaderCard();

  @override
  Widget build(BuildContext context) {
    final String todayDate = DateFormat('MMMM d, yyyy').format(DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CustomText(
                  'Meeting Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                CustomText(
                  '$todayDate · AI Processed',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyInsightsCard extends StatefulWidget {
  const _KeyInsightsCard();

  @override
  State<_KeyInsightsCard> createState() => _KeyInsightsCardState();
}

class _KeyInsightsCardState extends State<_KeyInsightsCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFFF973D1),
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: CustomText(
                    'Key Insights',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ),
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF9CA3AF),
                  size: 20,
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            Obx(() {
              if (Get.find<TextResultController>().keyInsights.isEmpty) {
                return const CustomText(
                  'Insights are being generated or not available for this record.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF9CA3AF),
                  ),
                );
              }
              return Column(
                children: Get.find<TextResultController>()
                    .keyInsights
                    .map((insight) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _BulletText(insight),
                        ))
                    .toList(),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  final String text;

  const _BulletText(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.star_rounded, size: 14, color: Color(0xFFF973D1)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: CustomText(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF4B5563),
            ),
          ),
        ),
      ],
    );
  }
}

class _TranscriptCard extends StatelessWidget {
  final String text;

  const _TranscriptCard({required this.text});

  @override
  Widget build(BuildContext context) {
    final String content = text.trim().isEmpty
        ? '"Alright everyone, let\'s get started with the Q4 planning..."'
        : text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.description_rounded,
                color: Color(0xFF6366F1),
                size: 20,
              ),
              SizedBox(width: 8),
              CustomText(
                'Full Transcript',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CustomText(
            content,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}
class _AISummarizingView extends StatefulWidget {
  const _AISummarizingView();

  @override
  State<_AISummarizingView> createState() => _AISummarizingViewState();
}

class _AISummarizingViewState extends State<_AISummarizingView>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Color(0xFF8B5CF6),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const CustomText(
                    'AI is analyzing your notes...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const CustomText(
                    'Structuring key insights and action items',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _ShimmerBox(
              controller: _shimmerController,
              height: MediaQuery.of(context).size.height * 0.4,
              borderRadius: 16,
            ),

          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final AnimationController controller;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.controller,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final double gradientPosition = controller.value * 2 - 1;
        return Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors:  [
                Color(0xFFE6DFFF),
                Color(0xFFF3F4F6),
                Color(0xFFE6DFFF),

               ],
              stops: [
                (gradientPosition - 0.3).clamp(0.0, 1.0),
                gradientPosition.clamp(0.0, 1.0),
                (gradientPosition + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

