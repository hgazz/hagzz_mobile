import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/features/profile/view/widgets/delete_account/delete_account.dart';
import 'package:bookit/features/profile/view/widgets/language_widget/language_widget.dart';
import 'package:bookit/features/profile/view/widgets/logout_widget/logout_widget.dart';
import 'package:bookit/features/profile/view/widgets/profile_menu_item_widget.dart';
import 'package:bookit/features/profile/view/widgets/user_data_widget/user_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = CachedVariables.token != null;
    ProfileMenuItemWidget item(String title, IconData icon, String route) =>
        ProfileMenuItemWidget(
            title: title,
            icon: icon,
            onTap: () => Navigator.pushNamed(context, route));
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(context.t('account.title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          signedIn ? const UserDataWidget() : const _GuestCard(),
          const SizedBox(height: 16),
          if (signedIn)
            MenuGroup(children: [
              item(AppStrings.saved, Symbols.bookmark, RouteConstants.saved),
              item('account.following', Symbols.groups,
                  RouteConstants.following),
              item(AppStrings.activities, Symbols.sports_soccer,
                  RouteConstants.updateSports),
              item(AppStrings.inviteYourFriends, Symbols.person_add,
                  RouteConstants.inviteFriend),
            ]),
          MenuGroup(children: [
            const ProfileMenuItemWidget(
                title: AppStrings.language,
                icon: Symbols.language,
                onTap: null,
                trailing: LanguageWidget()),
            item(AppStrings.support, Symbols.support_agent,
                RouteConstants.support),
            item(AppStrings.terms, Symbols.description,
                RouteConstants.termsAndConditions),
          ]),
          if (signedIn)
            const MenuGroup(children: [LogoutWidget(), DeleteAccountWidget()]),
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) => Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.t('account.guestTitle'),
                style: appFont(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Palette.ink)),
            const SizedBox(height: 4),
            Text(context.t('account.guestText'),
                style: appFont(fontSize: 14, color: Palette.inkSoft)),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () =>
                    Navigator.pushNamed(context, RouteConstants.enterPhone),
                child: Text(context.t('status.signIn'))),
            const SizedBox(height: 8),
            OutlinedButton(
                onPressed: () => Navigator.pushNamed(
                    context, RouteConstants.createAnAccount),
                child: Text(context.t('account.createAccount'))),
          ],
        ),
      );
}
