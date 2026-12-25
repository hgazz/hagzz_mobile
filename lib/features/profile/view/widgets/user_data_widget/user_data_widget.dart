import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/features/edit_profile/view_model/edit_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

class UserDataWidget extends StatelessWidget {
  const UserDataWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EditProfileCubit, EditProfileState>(
        builder: (context, _) {
          final profile =
              EditProfileCubit.get(context).userModel?.data?.profile;
          return Surface(
            onTap: () =>
                Navigator.pushNamed(context, RouteConstants.editProfile),
            child: Row(
              children: [
                PersonAvatar(profile?.image, radius: 30, color: Palette.lemon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile?.name ?? '',
                          style: appFont(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Palette.ink)),
                      Text(profile?.phone ?? '',
                          textDirection: TextDirection.ltr,
                          style: appFont(fontSize: 14, color: Palette.inkSoft)),
                    ],
                  ),
                ),
                Tooltip(
                    message: context.t('account.edit'),
                    child: const Icon(Symbols.edit, color: Palette.ink)),
              ],
            ),
          );
        },
      );
}
