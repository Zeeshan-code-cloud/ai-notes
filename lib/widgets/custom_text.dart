import 'package:flutter/material.dart';
import 'package:ai_meeting_notes/utils/export.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  const CustomText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: style ??
          GoogleFonts.inter(
            textStyle: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
              fontFamily: 'Lufga',
            ),
          ),
    );
  }
}
