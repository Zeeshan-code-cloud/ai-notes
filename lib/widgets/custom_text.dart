import 'package:flutter/material.dart';
import 'package:ai_meeting_notes/utils/export.dart';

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
    const TextStyle baseStyle = TextStyle(
      fontFamily: 'Lufga',
      fontSize: 16,
      color: AppColors.textPrimary,
    );

    return Text(
      text,
      textAlign: textAlign,
      style: style != null ? baseStyle.merge(style) : baseStyle,
    );
  }
}
