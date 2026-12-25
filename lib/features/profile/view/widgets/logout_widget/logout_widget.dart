import 'package:bookit/core/design/formats.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:bookit/features/profile/view/widgets/bottom_sheet_widget.dart';
import 'package:bookit/features/profile/view/widgets/delete_account_validation_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/helper/router/rout_constants.dart';
import '../../../../../core/util/constants/app_alert/app_alert.dart';
import '../../../../../core/util/constants/app_functions/app_functions.dart';
import '../../../../../core/util/constants/app_strings/app_strings.dart';
import '../../../../auth/view_model/auth_cubit/auth_cubit.dart';
import '../../../../auth/view_model/auth_cubit/auth_state.dart';
import '../../../../bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import '../profile_menu_item_widget.dart';

class LogoutWidget extends StatelessWidget {
  const LogoutWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LogoutSuccessState) {
          AppAlert.success(
              message: context.t('session.signedOut'), context: context);
          AppFunctions.namedNavigateAndFinishTo(
              context: context, navigatedScreen: RouteConstants.enterPhone);
          BottomNavBarCubit.get(context).changeIndex(0);
        }
      },
      builder: (context, state) {
        return ProfileMenuItemWidget(
          title: AppStrings.signOut,
          icon: Symbols.logout,
          danger: true,
          onTap: () {
            showModalBottomSheet(
                context: context,
                builder: (context) {
                  return BottomSheetWidget(
                    height: MediaQuery.of(context).size.height * 0.30,
                    title: AppStrings.signOut,
                    child: DeleteAccountAndSignOutValidationWidget(
                        type: DeleteAccountAndSignOutValidationType.signOut),
                  );
                });
          },
        );
      },
    );
  }
}
