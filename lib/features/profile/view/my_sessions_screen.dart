import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/util/constants/app_alert/app_alert.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import 'package:bookit/features/profile/view_model/my_sessions_cubit/my_sessions_cubit.dart';
import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view/widgets/court_booking_card.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Courts and trainings the player booked, upcoming and past.
class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key, required this.isBack});

  final bool isBack;

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> {
  bool _past = false;

  @override
  void initState() {
    super.initState();
    context.read<MySessionsCubit>().load();
  }

  Future<void> _cancel(CourtBooking booking) async {
    final confirmed = await showAppSheet<bool>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.t('bookings.cancelTitle'),
              style: appFont(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Palette.ink)),
          const SizedBox(height: 6),
          Text(context.t('bookings.cancelText'),
              style: appFont(fontSize: 14, color: Palette.inkSoft)),
          const SizedBox(height: 20),
          FilledButton(
              key: const Key('confirm-cancel'),
              style: FilledButton.styleFrom(
                  backgroundColor: Palette.danger,
                  foregroundColor: Palette.paper),
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.t('bookings.cancel'))),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.t('bookings.keep'))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await context.read<MySessionsCubit>().cancelCourt(booking);
      if (mounted) {
        AppAlert.success(
            message: context.t('bookings.cancelled'), context: context);
      }
    } on VenuesException catch (error) {
      if (!mounted) return;
      AppAlert.error(
          message: error.message ?? context.t('status.sendFailed'),
          messageDuration: 5,
          context: context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: widget.isBack,
            title: Text(context.t('bookings.title'))),
        body: CachedVariables.token == null
            ? StatusView.signIn(context,
                title: context.t('bookings.guestTitle'),
                message: context.t('bookings.guestText'))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: SegmentedTabs<bool>(
                      values: {
                        false: context.t('bookings.upcoming'),
                        true: context.t('bookings.past'),
                      },
                      selected: _past,
                      onChanged: (past) => setState(() => _past = past),
                    ),
                  ),
                  Expanded(
                      child: BlocBuilder<MySessionsCubit, MySessionsState>(
                          builder: _list)),
                ],
              ),
      );

  Widget _list(BuildContext context, MySessionsState state) {
    final cubit = context.read<MySessionsCubit>();
    if (state.status == LoadStatus.loading) {
      return const LoadingList(itemHeight: 132);
    }
    if (state.status == LoadStatus.failed) {
      return StatusView.error(context, cubit.load);
    }
    final courts = _past ? state.pastCourts : state.upcomingCourts;
    final trainings = _past ? state.pastTrainings : state.upcomingTrainings;
    if (courts.isEmpty && trainings.isEmpty) {
      if (state.incomplete) return StatusView.error(context, cubit.load);
      return _past
          ? StatusView(
              icon: Symbols.history, title: context.t('bookings.emptyPast'))
          : StatusView(
              icon: Symbols.confirmation_number,
              title: context.t('bookings.emptyUpcoming'),
              message: context.t('bookings.emptyUpcomingText'),
              actionLabel: context.t('bookings.find'),
              onAction: () {
                BottomNavBarCubit.get(context)
                    .changeIndex(BottomNavBarCubit.explore);
                Navigator.popUntil(context, (route) => route.isFirst);
              });
    }
    return RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final booking in courts) ...[
            CourtBookingCard(booking,
                onCancel: booking.canCancel ? () => _cancel(booking) : null),
            const SizedBox(height: 12),
          ],
          for (final training in trainings) ...[
            TrainingCardWidget(
                isVertical: true, isPast: true, trainingItem: training),
            const SizedBox(height: 12),
          ],
          if (state.incomplete)
            TextButton.icon(
                onPressed: cubit.load,
                icon: const Icon(Symbols.refresh),
                label: Text(context.t('status.errorTitle'))),
        ],
      ),
    );
  }
}
