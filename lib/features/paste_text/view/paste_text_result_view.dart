import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';

class PasteTextResultView extends StatelessWidget {
  final String originalText;

  const PasteTextResultView({super.key, required this.originalText});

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
          child: Padding(
            padding: AppUtils.screenPadding(context).copyWith(top: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomAppBar(
                  title: 'Meeting Summary',
                  trailing: _ResultMenuButton(),
                ),
                const SizedBox(height: 24),
                const _SummaryHeaderCard(),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const _KeyInsightsCard(),
                        const SizedBox(height: 16),
                        _TranscriptCard(text: originalText),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _ResultMenuAction {
  translate,
  editSummary,
  listenSummary,
  exportPdf,
  deleteRecord,
}

class _ResultMenuButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ResultMenuAction>(
      padding: EdgeInsets.zero,
      offset: const Offset(0, 36),
      elevation: 0,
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
            _ResultMenuItem(
              action: _ResultMenuAction.deleteRecord,
              iconPath: AppAssets.menuDelete,
              label: 'Delete Record',
              isDestructive: true,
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
              label: 'Summarize',
              onPressed: () {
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CustomText(
                  'Meeting Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: 4),
                CustomText(
                  'October 24, 2023 · 45 min',
                  style: TextStyle(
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

class _KeyInsightsCard extends StatelessWidget {
  const _KeyInsightsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFFF973D1), size: 20),
              SizedBox(width: 8),
              CustomText(
                'Key Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _BulletText(
            'The team agreed to prioritize the mobile-first redesign for the upcoming quarter.',
          ),
          SizedBox(height: 8),
          _BulletText(
            'Focus on improving user retention through onboarding and in-app guidance.',
          ),
          SizedBox(height: 8),
          _BulletText(
            'Key action items were assigned to product, design, and marketing teams.',
          ),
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
        borderRadius: BorderRadius.circular(24),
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
