import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/court_art.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/cach/cached_variables.dart';
import 'package:bookit/core/util/constants/app_alert/app_alert.dart';
import 'package:bookit/features/bottom_nav_bar/view_model/bottom_nav_bar_cubit.dart';
import 'package:bookit/features/venues/data/venues_api.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view/widgets/booking_sheets.dart';
import 'package:bookit/features/venues/view/widgets/day_strip.dart';
import 'package:bookit/features/venues/view/widgets/slot_grid.dart';
import 'package:bookit/features/venues/view_model/court_cubit.dart';
import 'package:bookit/features/venues/view_model/courts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';

/// One court: pick a day, a start time and a duration, then book.
class CourtScreen extends StatelessWidget {
  const CourtScreen(
      {super.key,
      required this.courtId,
      this.court,
      this.startsAt,
      this.pickTime = false,
      this.api = const VenuesApi()});

  final int courtId;
  final Court? court;

  /// Day to open; with [pickTime] also the time to select.
  final DateTime? startsAt;
  final bool pickTime;
  final VenuesApi api;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => CourtCubit(courtId,
            court: court,
            date: startsAt,
            startsAt: pickTime ? startsAt : null,
            api: api)
          ..load(),
        child: const _CourtView(),
      );
}

class _CourtView extends StatelessWidget {
  const _CourtView();

  Future<void> _book(BuildContext context) async {
    final cubit = context.read<CourtCubit>();
    final court = cubit.state.court!;
    final selection = cubit.state.selection!;
    if (CachedVariables.token == null) return askToSignIn(context);
    if (!await confirmBooking(context, court, selection)) return;
    try {
      final booking = await cubit.book();
      if (!context.mounted) return;
      final openBookings = await showBookingTicket(context, booking);
      if (openBookings && context.mounted) {
        BottomNavBarCubit.get(context).changeIndex(BottomNavBarCubit.bookings);
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } on VenuesException catch (error) {
      if (!context.mounted) return;
      if (error.needsSignIn) return askToSignIn(context);
      AppAlert.error(
          message: error.message ?? context.t('status.sendFailed'),
          messageDuration: 5,
          context: context);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CourtCubit, CourtState>(builder: (context, state) {
        final cubit = context.read<CourtCubit>();
        final court = state.court;
        if (court == null) {
          return Scaffold(
            appBar: AppBar(),
            body: state.status == LoadStatus.failed
                ? StatusView.error(context, cubit.load)
                : const LoadingList(),
          );
        }
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 188,
                backgroundColor: court.visual.surface,
                foregroundColor: Colors.white,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: CourtArt(court.visual)),
              ),
              SliverToBoxAdapter(child: _CourtInfo(court)),
              SliverToBoxAdapter(
                child: DayStrip(
                  today: state.day?.today ?? DateTime.now(),
                  daysAhead: state.day?.maxDaysAhead ?? 14,
                  selected: state.date,
                  onSelected: cubit.chooseDate,
                ),
              ),
              SliverToBoxAdapter(child: _times(context, state)),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
          bottomNavigationBar: _BookBar(
              state: state, court: court, onBook: () => _book(context)),
        );
      });

  Widget _times(BuildContext context, CourtState state) {
    final cubit = context.read<CourtCubit>();
    if (state.status == LoadStatus.loading) {
      return const Padding(
          padding: EdgeInsets.all(Gap.page), child: LoadingBlock(height: 220));
    }
    if (state.status == LoadStatus.failed) {
      return StatusView.error(context, cubit.load);
    }
    final slots = state.day!.slots;
    if (!slots.any((slot) => slot.isAvailable)) {
      return StatusView(
          icon: Symbols.event_busy,
          title: context.t('court.noTimes'),
          message: context.t('court.noTimesText'));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      child: SlotGrid(
          slots: slots, selection: state.selection, onSelected: cubit.select),
    );
  }
}

class _CourtInfo extends StatelessWidget {
  const _CourtInfo(this.court);

  final Court court;

  Future<void> _open(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No app on the phone can open it; the address and number stay visible.
    }
  }

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    final opens = formats.clock(court.opensAt);
    final closes = formats.clock(court.closesAt);
    final place = [court.venueName, court.address]
        .whereType<String>()
        .where((text) => text.trim().isNotEmpty)
        .toList();
    final phone = court.phone?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(court.name,
              style: appFont(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Palette.ink)),
          const SizedBox(height: 2),
          Text(
              context.t('court.perHour',
                  {'price': formats.money(court.hourlyPrice, court.currency)}),
              style: appFont(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Palette.leaf)),
          if ((court.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(court.description!,
                style: appFont(fontSize: 14, color: Palette.ink)),
          ],
          const SizedBox(height: 12),
          if (place.isNotEmpty)
            IconLine(
                Symbols.location_on, place.join(context.isArabic ? '، ' : ', '),
                maxLines: 3),
          if (opens != null && closes != null) ...[
            const SizedBox(height: 6),
            IconLine(Symbols.schedule,
                context.t('court.hours', {'from': opens, 'to': closes})),
          ],
          if ((court.capacity ?? 0) > 0) ...[
            const SizedBox(height: 6),
            IconLine(Symbols.group,
                context.t('court.players', {'count': '${court.capacity}'})),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              if (place.isNotEmpty)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _open(Uri.https(
                        'www.google.com',
                        '/maps/search/',
                        {'api': '1', 'query': place.join(', ')})),
                    icon: const Icon(Symbols.directions, size: 20),
                    label: Text(context.t('court.directions')),
                  ),
                ),
              if (place.isNotEmpty && phone.isNotEmpty)
                const SizedBox(width: 8),
              if (phone.isNotEmpty)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _open(Uri(scheme: 'tel', path: phone)),
                    icon: const Icon(Symbols.call, size: 20),
                    label: Text(context.t('court.call')),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.t('court.pickTime'),
              style: appFont(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Palette.ink)),
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar(
      {required this.state, required this.court, required this.onBook});

  final CourtState state;
  final Court court;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final selection = state.selection;
    if (selection == null) {
      return ActionBarSurface(
          child: FilledButton(
              onPressed: null, child: Text(context.t('court.chooseFirst'))));
    }
    final formats = Formats(context);
    final cubit = context.read<CourtCubit>();
    final free = !state.booking;
    return ActionBarSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        formats.timeRange(selection.startsAt, selection.endsAt),
                        style: appFont(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Palette.ink)),
                    Text(formats.duration(selection.minutes),
                        style: appFont(fontSize: 13, color: Palette.inkSoft)),
                  ],
                ),
              ),
              IconButton.outlined(
                  tooltip: context.t('court.shorter'),
                  onPressed:
                      free && selection.canShorten ? cubit.shorten : null,
                  icon: const Icon(Symbols.remove)),
              IconButton.outlined(
                  tooltip: context.t('court.longer'),
                  onPressed: free && selection.canExtend ? cubit.extend : null,
                  icon: const Icon(Symbols.add)),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const Key('book-court'),
            onPressed: free ? onBook : null,
            child: Row(
              children: [
                Expanded(child: Text(context.t('court.book'))),
                if (state.booking)
                  const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5))
                else
                  Text(formats.money(
                      court.priceFor(selection.minutes), court.currency)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
