import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/court_art.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:flutter/material.dart';

/// The two things the app does: a court by the hour, or a weekly training.
/// The first shows a court, the second a week with its training days.
class ModeTiles extends StatelessWidget {
  const ModeTiles(
      {super.key, required this.onCourts, required this.onTrainings});

  final VoidCallback onCourts;
  final VoidCallback onTrainings;

  @override
  Widget build(BuildContext context) {
    final padel = SportVisual.of(id: 17);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              key: const Key('mode-courts'),
              color: padel.surface,
              textColor: Colors.white,
              title: context.t('home.courtTitle'),
              text: context.t('home.courtText'),
              onTap: onCourts,
              art: CourtArt(padel),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Tile(
              key: const Key('mode-trainings'),
              color: Palette.lemon,
              textColor: Palette.ink,
              title: context.t('home.trainingTitle'),
              text: context.t('home.trainingText'),
              onTap: onTrainings,
              art: const ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: WeekStrip({6, 1, 3},
                        size: 26,
                        on: Colors.white,
                        off: Color(0x1F1A1A1A),
                        offText: Palette.ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(
      {super.key,
      required this.color,
      required this.textColor,
      required this.title,
      required this.text,
      required this.onTap,
      required this.art});

  final Color color;
  final Color textColor;
  final String title;
  final String text;
  final VoidCallback onTap;
  final Widget art;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 92, width: double.infinity, child: art),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: appFont(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textColor)),
                    const SizedBox(height: 2),
                    Text(text, style: appFont(fontSize: 13, color: textColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
