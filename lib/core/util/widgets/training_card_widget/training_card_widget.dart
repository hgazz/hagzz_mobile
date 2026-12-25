import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/models/api_models/training_model/training_model.dart';
import 'package:bookit/core/util/widgets/save_icon_widget/view/save_icon_widget.dart';
import 'package:bookit/features/session/model/local_model/session_model.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// A training in a list: what, who, which days and for how much.
class TrainingCardWidget extends StatelessWidget {
  /// Fills the width; otherwise it is sized for a horizontal list.
  final bool isVertical;

  /// Hides the price and free places, for trainings already booked.
  final bool isPast;
  final TrainingModel? trainingItem;
  final int? index;

  const TrainingCardWidget(
      {super.key,
      required this.isVertical,
      required this.isPast,
      required this.trainingItem,
      this.index});

  @override
  Widget build(BuildContext context) {
    final training = trainingItem;
    final width = isVertical
        ? null
        : (MediaQuery.sizeOf(context).width * .84).clamp(0.0, 360.0);
    if (training == null) return LoadingBlock(height: 200, width: width);

    final formats = Formats(context);
    final visual =
        SportVisual.of(id: training.sportId, name: training.sportName);
    final hours = [
      formats.clock(training.startTime),
      formats.clock(training.endTime)
    ].whereType<String>().join(' – ');
    final details = [
      if ((training.level ?? '').isNotEmpty)
        isForEveryone(training.level)
            ? context.t('training.levelAll')
            : training.level!,
      if ((training.ageGroup ?? '').isNotEmpty)
        isForEveryone(training.ageGroup)
            ? context.t('training.agesAll')
            : training.ageGroup!,
    ].join(context.isArabic ? '، ' : ', ');
    final address = (training.address ?? '').trim();

    return SizedBox(
      width: width,
      child: Surface(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        onTap: () => Navigator.pushNamed(context, RouteConstants.sessions,
            arguments: SessionLocalModel(sessionId: training.id ?? 0)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SportBadge(visual),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(training.name ?? '',
                          maxLines: isVertical ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: appFont(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Palette.ink)),
                      Text(training.academy?.commercialName ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appFont(fontSize: 13, color: Palette.inkSoft)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SaveIconWidget(
                  key: ValueKey('save-${training.id}-${training.isSaved}'),
                  id: training.id ?? 0,
                  isSaved: training.isSaved ?? false,
                  index: index,
                  getSaveValue: (value) => training.isSaved = value,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (training.classDays.isNotEmpty) ...[
              WeekStrip(training.classDays),
              const SizedBox(height: 10),
            ],
            if (hours.isNotEmpty) IconLine(Symbols.schedule, hours),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              IconLine(Symbols.signal_cellular_alt, details),
            ],
            if (address.isNotEmpty) ...[
              const SizedBox(height: 4),
              IconLine(Symbols.location_on, address),
            ],
            if (!isPast) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                      child: TrainingPrice(training.price, training.finalPrice,
                          currency: training.currency)),
                  TrainingSeats(
                      max: training.maxPlayers, joined: training.joinsCount),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The price to pay, with the old price struck out when it is reduced.
class TrainingPrice extends StatelessWidget {
  const TrainingPrice(this.price, this.finalPrice,
      {super.key, required this.currency, this.size = 17});

  final num? price;
  final num finalPrice;
  final String currency;
  final double size;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(formats.money(finalPrice, currency),
            style: appFont(
                fontSize: size,
                fontWeight: FontWeight.w700,
                color: Palette.ink)),
        if ((price ?? 0) > finalPrice)
          Text(formats.money(price!, currency),
              style: appFont(
                  fontSize: 13,
                  color: Palette.inkSoft,
                  decoration: TextDecoration.lineThrough)),
      ],
    );
  }
}

class TrainingSeats extends StatelessWidget {
  const TrainingSeats({super.key, required this.max, required this.joined});

  final num? max;
  final num? joined;

  @override
  Widget build(BuildContext context) {
    if ((max ?? 0) <= 0) return const SizedBox.shrink();
    final left = (max! - (joined ?? 0)).toInt();
    return Text(
        left > 0
            ? context.t('training.seats', {'left': '$left'})
            : context.t('training.full'),
        style: appFont(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: left > 3 ? Palette.leaf : Palette.danger));
  }
}
