import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_keys.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/features/profile/view_model/profile_cubit/profile_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Shows the app in the language saved on the account that just signed in.
Future<void> applyAccountLanguage(BuildContext context, String? lang) async {
  final code = lang == 'en' ? 'en' : 'ar';
  ProfileCubit.get(context).changeLanguage(isEnglish: code == 'en');
  if (EasyLocalization.of(context) == null) return;
  context.setLocale(Locale(code, ''));
  await CacheHelper.setData(key: CachedKeys.lang, value: code);
  CachedVariables.lang = await CacheHelper.getData(key: 'lang');
}
