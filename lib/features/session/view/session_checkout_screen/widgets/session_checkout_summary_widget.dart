import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/util/widgets/training_card_widget/training_card_widget.dart';
import 'package:bookit/features/session/model/training_details_response_model.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// What the player is about to pay for.
class SessionCheckoutSummaryWidget extends StatelessWidget {
  final Training training;

  const SessionCheckoutSummaryWidget({super.key, required this.training});

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    final hours = [
      formats.clock(training.startTime),
      formats.clock(training.endTime)
    ].whereType<String>().join(' – ');
    final address = (training.address?.address ?? '').trim();
    return Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SportBadge(SportVisual.of(
                  id: training.sport?.id ?? training.sportId,
                  name: training.sport?.name)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(training.name ?? '',
                        style: appFont(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Palette.ink)),
                    Text(training.academy?.commercialName ?? '',
                        style: appFont(fontSize: 13, color: Palette.inkSoft)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (training.classDays.isNotEmpty) ...[
            WeekStrip(training.classDays),
            const SizedBox(height: 10),
          ],
          if (hours.isNotEmpty) IconLine(Symbols.schedule, hours),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 4),
            IconLine(Symbols.location_on, address, maxLines: 2),
          ],
          if ((training.classesCount ?? 0) > 0) ...[
            const SizedBox(height: 4),
            IconLine(
                Symbols.event_repeat,
                context.t(
                    'training.classes', {'count': '${training.classesCount}'})),
          ],
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                  child: Text(context.t('court.total'),
                      style: appFont(fontSize: 15, color: Palette.inkSoft))),
              TrainingPrice(training.price, training.finalPrice,
                  currency: training.currency, size: 20),
            ],
          ),
          if (training.payAtAcademy) ...[
            const SizedBox(height: 12),
            IconLine(Symbols.payments, context.t('training.payAtAcademy'),
                maxLines: 2),
          ],
          if (training.payWithGeidea) ...[
            const SizedBox(height: 12),
            IconLine(Symbols.credit_card, context.t('pay.withCard'),
                maxLines: 2),
          ],
        ],
      ),
    );
  }
}
