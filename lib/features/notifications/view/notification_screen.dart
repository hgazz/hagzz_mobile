import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/features/notifications/model/enum_model/enum_details_models.dart';
import 'package:bookit/features/notifications/view/widgets/page_view_widget/page_view_widget.dart';
import 'package:bookit/features/notifications/view/widgets/selected_tab_notification_widget.dart';
import 'package:bookit/features/notifications/view_model/notification_cubit.dart';
import 'package:bookit/features/profile/view/widgets/header_widget.dart';
import 'package:flutter/material.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    NotificationCubit.get(context).page = 1;
    NotificationCubit.get(context).notificationsModel = null;
    NotificationCubit.get(context).currentNotificationTab =
        NotificationTabs.present;
    NotificationCubit.get(context).getNotifications();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HeaderWidget(
              backOnPressed: () {
                NotificationCubit.get(context).page = 1;
                NotificationCubit.get(context).notificationsModel = null;
                NotificationCubit.get(context).currentNotificationTab =
                    NotificationTabs.present;

                Navigator.pop(context);
              },
              title: AppStrings.notifications,
            ),
            const SelectedTabNotificationWidget(),
            NotificationPageViewWidget(),
            // NotificationListWidget(),
          ],
        ),
      ),
    );
  }
}
