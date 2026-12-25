import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_keys.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/features/profile/view_model/profile_cubit/profile_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// The language picked before signing in. It wins over the one saved on the
/// account, and stays here until the account has it too.
String? pickedLanguage;

/// Shows the app in [code] and remembers it on this phone.
Future<void> showLanguage(BuildContext context, String code) async {
  // Set before the screens rebuild, so they load in the new language.
  CachedVariables.lang = code;
  ProfileCubit.get(context).changeLanguage(isEnglish: code == 'en');
  if (EasyLocalization.of(context) != null) {
    context.setLocale(Locale(code, ''));
  }
  await CacheHelper.setData(key: CachedKeys.lang, value: code);
}

/// Shows the app in the language saved on the account that just signed in.
Future<void> applyAccountLanguage(BuildContext context, String? lang) async {
  if (pickedLanguage != null) return;
  await showLanguage(context, lang == 'en' ? 'en' : 'ar');
}

/// Follows the language of the signed-in account, or gives the account the
/// language that was picked before signing in.
Future<void> syncAccountLanguage(BuildContext context, String? lang) async {
  final picked = pickedLanguage;
  if (picked != null) {
    if (picked != lang) {
      final saved = await ProfileCubit.get(context)
          .sendLanguage(isEnglish: picked == 'en');
      if (!saved) return;
    }
    if (pickedLanguage == picked) pickedLanguage = null;
    return;
  }
  if (lang == null || lang == CachedVariables.lang) return;
  await showLanguage(context, lang);
}
