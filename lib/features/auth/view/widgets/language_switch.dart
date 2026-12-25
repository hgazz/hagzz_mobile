import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/features/auth/social/account_language.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Names the other language, written in that language, and switches to it.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final other = context.locale.languageCode == 'en' ? 'ar' : 'en';
    return TextButton.icon(
      key: const Key('language-switch'),
      onPressed: () {
        pickedLanguage = other;
        showLanguage(context, other);
      },
      icon: const Icon(Icons.language, size: 20, color: Palette.ink),
      label: Text(
        other == 'en' ? 'English' : 'العربية',
        style: appFont(
            fontSize: 14, fontWeight: FontWeight.w600, color: Palette.ink),
      ),
    );
  }
}
