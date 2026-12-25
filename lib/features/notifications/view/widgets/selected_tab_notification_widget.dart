import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/features/notifications/model/enum_model/enum_details_models.dart';
import 'package:bookit/features/notifications/view_model/notification_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectedTabNotificationWidget extends StatelessWidget {
  const SelectedTabNotificationWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, _) {
          final cubit = NotificationCubit.get(context);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedTabs<NotificationTabs>(
              values: {
                NotificationTabs.present: context.t(AppStrings.present),
                NotificationTabs.past: context.t(AppStrings.past),
              },
              selected: cubit.currentNotificationTab,
              onChanged: (tab) => cubit.changeDetailsCategory(category: tab),
            ),
          );
        },
      );
}
