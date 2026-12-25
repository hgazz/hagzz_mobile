import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/features/notifications/model/enum_model/enum_details_models.dart';
import 'package:bookit/features/notifications/view/widgets/notification_card_widget.dart';
import 'package:bookit/features/notifications/view_model/notification_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

/// The notifications of the chosen tab.
class NotificationPageViewWidget extends StatelessWidget {
  const NotificationPageViewWidget({super.key});

  @override
  Widget build(BuildContext context) => Expanded(
        child: BlocConsumer<NotificationCubit, NotificationState>(
          listenWhen: (_, state) => state is MakeNotificationReadSuccessState,
          listener: (context, _) =>
              NotificationCubit.get(context).getNotifications(myPage: 1),
          builder: (context, state) {
            final cubit = NotificationCubit.get(context);
            final data = cubit.notificationsModel?.data;
            if (data == null) {
              return state is GetNotificationErrorState
                  ? StatusView.error(
                      context, () => cubit.getNotifications(myPage: 1))
                  : const LoadingList(itemHeight: 96);
            }
            final isNew =
                cubit.currentNotificationTab == NotificationTabs.present;
            final items =
                (isNew ? data.newNotifications : data.pastNotifications) ??
                    const [];
            if (items.isEmpty) {
              return StatusView(
                  icon: Symbols.notifications,
                  title: context.t(isNew
                      ? 'notifications.noneNew'
                      : 'notifications.nonePast'),
                  message: context.t('notifications.noneText'));
            }
            final pages = isNew ? cubit.newTotalPages : cubit.pastTotalPages;
            return RefreshIndicator(
              onRefresh: () => cubit.getNotifications(myPage: 1),
              child: NotificationListener<ScrollNotification>(
                onNotification: (scroll) {
                  if (state is! GetNotificationLoadingState &&
                      state is! GetNotificationErrorState &&
                      scroll.metrics.extentAfter < 300 &&
                      pages >= cubit.page) {
                    cubit.getNotifications();
                  }
                  return false;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => InkWell(
                      onTap: isNew
                          ? () => cubit.makeNotificationRead(
                              id: items[index].id ?? '')
                          : null,
                      child: NotificationCardWidget(data: items[index])),
                ),
              ),
            );
          },
        ),
      );
}
