import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view/court_screen.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class CourtBookingCard extends StatelessWidget {
  const CourtBookingCard(this.booking, {super.key, this.onCancel});

  final CourtBooking booking;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    final cancelled =
        booking.status == 'cancelled' || booking.status == 'no_show';
    return Surface(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => CourtScreen(courtId: booking.court.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SportBadge(booking.court.visual),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formats.fullDay(booking.startsAt),
                        style: appFont(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink)),
                    Text(formats.timeRange(booking.startsAt, booking.endsAt),
                        style: appFont(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Palette.ink)),
                  ],
                ),
              ),
              Text(context.t('bookings.status_${booking.status}'),
                  style: appFont(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cancelled ? Palette.danger : Palette.leaf)),
            ],
          ),
          const SizedBox(height: 12),
          IconLine(
              Symbols.location_on,
              '${booking.court.name}، ${booking.court.venueName}'
                  .replaceAll('،', context.isArabic ? '،' : ','),
              maxLines: 2),
          const SizedBox(height: 4),
          IconLine(Symbols.confirmation_number, booking.reference),
          if (!cancelled) ...[
            const SizedBox(height: 4),
            IconLine(
                Symbols.payments,
                booking.remaining > 0
                    ? context.t('bookings.payLeft', {
                        'amount': formats.money(
                            booking.remaining, booking.court.currency)
                      })
                    : context.t('bookings.paid')),
          ],
          if (onCancel != null) ...[
            const SizedBox(height: 8),
            TextButton(
                key: ValueKey('cancel-${booking.id}'),
                style: TextButton.styleFrom(
                    foregroundColor: Palette.danger, padding: EdgeInsets.zero),
                onPressed: onCancel,
                child: Text(context.t('bookings.cancel'))),
          ],
        ],
      ),
    );
  }
}
