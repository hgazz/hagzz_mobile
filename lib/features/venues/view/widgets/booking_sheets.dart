import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/court_art.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: appFont(fontSize: 14, color: Palette.inkSoft)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: appFont(
                      fontSize: strong ? 18 : 14,
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
                      color: Palette.ink)),
            ),
          ],
        ),
      );
}

Widget _title(String text) => Text(text,
    style:
        appFont(fontSize: 20, fontWeight: FontWeight.w700, color: Palette.ink));

/// Shows what is about to be booked. Returns true when the player confirms.
Future<bool> confirmBooking(
    BuildContext context, Court court, SlotSelection selection) async {
  final confirmed = await showAppSheet<bool>(context, (context) {
    final formats = Formats(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context.t('court.confirmTitle')),
        const SizedBox(height: 12),
        _Row(context.t('bookings.court'), '${court.name}\n${court.venueName}'),
        _Row(context.t('court.date'), formats.fullDay(selection.startsAt)),
        _Row(context.t('court.time'),
            formats.timeRange(selection.startsAt, selection.endsAt)),
        _Row(context.t('court.duration'), formats.duration(selection.minutes)),
        const Divider(height: 24),
        _Row(context.t('court.total'),
            formats.money(court.priceFor(selection.minutes), court.currency),
            strong: true),
        const SizedBox(height: 4),
        IconLine(Symbols.payments, context.t('court.payAtVenue'), maxLines: 2),
        const SizedBox(height: 20),
        FilledButton(
            key: const Key('confirm-booking'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t('court.confirm'))),
      ],
    );
  });
  return confirmed ?? false;
}

Future<void> askToSignIn(BuildContext context) =>
    showAppSheet<void>(context, (context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context.t('court.signInTitle')),
          const SizedBox(height: 6),
          Text(context.t('court.signInText'),
              style: appFont(fontSize: 14, color: Palette.inkSoft)),
          const SizedBox(height: 20),
          FilledButton(
              onPressed: () =>
                  Navigator.popAndPushNamed(context, RouteConstants.enterPhone),
              child: Text(context.t('status.signIn'))),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: () => Navigator.popAndPushNamed(
                  context, RouteConstants.createAnAccount),
              child: Text(context.t('account.createAccount'))),
        ],
      );
    });

/// The ticket of a new booking. Returns true to go to the list of bookings.
Future<bool> showBookingTicket(
    BuildContext context, CourtBooking booking) async {
  final open = await showAppSheet<bool>(context, (context) {
    final formats = Formats(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Corner.card),
          child: SizedBox(
            height: 112,
            child: CourtArt(
              booking.court.visual,
              child: const Center(
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Palette.lemon,
                  child: Icon(Symbols.check, size: 34, color: Palette.ink),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _title(context.t('court.successTitle')),
        const SizedBox(height: 4),
        Text(context.t('court.successText'),
            style: appFont(fontSize: 14, color: Palette.inkSoft)),
        const SizedBox(height: 12),
        _Row(context.t('court.reference'), booking.reference, strong: true),
        const Divider(height: 16),
        _Row(context.t('bookings.court'),
            '${booking.court.name}\n${booking.court.venueName}'),
        _Row(context.t('court.date'), formats.fullDay(booking.startsAt)),
        _Row(context.t('court.time'),
            formats.timeRange(booking.startsAt, booking.endsAt)),
        _Row(context.t('court.total'),
            formats.money(booking.total, booking.court.currency)),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.t('court.myBookings'))),
        const SizedBox(height: 8),
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.t('status.done'))),
      ],
    );
  });
  return open ?? false;
}
