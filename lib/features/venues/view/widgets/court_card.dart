import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/court_art.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:bookit/features/venues/view/court_screen.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// A court in a list with its next free times. Tapping a time opens the court
/// with that time already picked.
class CourtCard extends StatelessWidget {
  const CourtCard(this.court, {super.key, this.date});

  final Court court;

  /// Day the times are for; null means today.
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    void open([DateTime? startsAt]) => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => CourtScreen(
                courtId: court.id,
                court: court,
                startsAt: startsAt ?? date,
                pickTime: startsAt != null)));

    return Surface(
      padding: EdgeInsets.zero,
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 96,
            width: double.infinity,
            child: CourtArt(court.visual),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(court.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appFont(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Palette.ink)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                        context.t('court.perHour', {
                          'price':
                              formats.money(court.hourlyPrice, court.currency)
                        }),
                        style: appFont(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Palette.ink)),
                  ],
                ),
                const SizedBox(height: 4),
                IconLine(Symbols.location_on, court.venueName),
                const SizedBox(height: 12),
                if (court.nextSlots.isEmpty)
                  Text(context.t('court.fullDay'),
                      style: appFont(fontSize: 13, color: Palette.inkSoft))
                else
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: i < court.nextSlots.length
                              ? _TimeChip(
                                  formats.time(court.nextSlots[i].startsAt),
                                  () => open(court.nextSlots[i].startsAt))
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Palette.lemonSoft,
        borderRadius: BorderRadius.circular(Corner.chip),
        child: InkWell(
          borderRadius: BorderRadius.circular(Corner.chip),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(label,
                      style: appFont(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Palette.ink)),
                ),
              ),
            ),
          ),
        ),
      );
}
