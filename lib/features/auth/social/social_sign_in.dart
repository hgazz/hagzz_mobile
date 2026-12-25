import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/analytics/analytics_service.dart';
import 'package:bookit/core/helper/cach/cach_helper.dart';
import 'package:bookit/core/helper/cach/cached_keys.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/constants/app_alert/app_alert.dart';
import 'package:bookit/features/auth/social/account_language.dart';
import 'package:bookit/features/auth/social/social_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// "or" followed by the Apple and Google buttons of this platform.
class SocialSignInButtons extends StatefulWidget {
  const SocialSignInButtons({super.key});

  @override
  State<SocialSignInButtons> createState() => _SocialSignInButtonsState();
}

class _SocialSignInButtonsState extends State<SocialSignInButtons> {
  bool _busy = false;

  Future<void> _signIn(SocialProvider provider) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await SocialAuth.instance.signIn(provider);
      final account = result?.account;
      if (account == null) return;
      await CacheHelper.setData(key: CachedKeys.token, value: account.token);
      await CacheHelper.setData(key: CachedKeys.userId, value: account.userId);
      CachedVariables.token = account.token;
      CachedVariables.userId = account.userId;
      AnalyticsService.logLogin();
      if (!mounted) return;
      await applyAccountLanguage(context, result!.language);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context, RouteConstants.bottomNavBar, (_) => false);
    } on SocialSignInException catch (error) {
      if (!mounted) return;
      AppAlert.error(
          message: error.message ?? context.t('social.failed'),
          context: context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = SocialAuth.instance.providers;
    if (providers.isEmpty) return const SizedBox.shrink();
    const radius = BorderRadius.all(Radius.circular(Corner.control));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(children: [
            const Expanded(child: Divider(color: Palette.line)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Palette.ink))
                  : Text(context.t('social.or'),
                      style: appFont(fontSize: 13, color: Palette.inkSoft)),
            ),
            const Expanded(child: Divider(color: Palette.line)),
          ]),
        ),
        if (providers.contains(SocialProvider.apple))
          SignInWithAppleButton(
            key: const Key('social-apple'),
            text: context.t('social.apple'),
            height: 52,
            borderRadius: radius,
            onPressed: () => _signIn(SocialProvider.apple),
          ),
        if (providers.length > 1) const SizedBox(height: 10),
        if (providers.contains(SocialProvider.google))
          OutlinedButton(
            key: const Key('social-google'),
            onPressed: () => _signIn(SocialProvider.google),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: Palette.paper,
              foregroundColor: Palette.ink,
              side: const BorderSide(color: Palette.line),
              shape: const RoundedRectangleBorder(borderRadius: radius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset('assets/icons/google.svg',
                    width: 20, height: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(context.t('social.google'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appFont(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Palette.ink)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Says which account the phone number will be linked to, and lets the player
/// drop it. Takes no space when nothing is waiting.
class PendingLinkNote extends StatelessWidget {
  const PendingLinkNote({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: SocialAuth.pending,
      builder: (context, _, __) {
        final link = SocialAuth.activeLink;
        if (link == null) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
          decoration: BoxDecoration(
            color: Palette.lemonSoft,
            borderRadius: BorderRadius.circular(Corner.control),
          ),
          child: Row(children: [
            Expanded(
              child: Text(
                context
                    .t('social.confirmPhone')
                    .replaceAll('{provider}', link.provider.label),
                style: appFont(fontSize: 14, color: Palette.ink),
              ),
            ),
            IconButton(
              key: const Key('social-cancel'),
              tooltip: context.t('social.cancel'),
              onPressed: () => SocialAuth.pending.value = null,
              icon: const Icon(Symbols.close, size: 20),
            ),
          ]),
        );
      },
    );
  }
}
