import 'package:bookit/core/design/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Which markings are painted on a playing surface.
enum CourtKind {
  padel,
  tennis,
  football,
  basketball,
  volleyball,
  pool,
  mat,
  plain
}

/// Icon, colour and court markings of one sport.
///
/// The server sends the same fallback picture for every sport, so the app
/// recognises the sport itself: by id first, then by its name, so sports added
/// later still get a fitting icon.
class SportVisual {
  const SportVisual(this.icon, this.surface, this.court);

  final IconData icon;
  final Color surface;
  final CourtKind court;

  /// Played on a surface that venues rent by the hour.
  bool get hasCourts => court != CourtKind.plain && court != CourtKind.mat;

  static const _blue = Color(0xFF2353B8);
  static const _pitch = Color(0xFF1C7A43);
  static const _clay = Color(0xFFB4502B);
  static const _wood = Color(0xFFA8651F);
  static const _sand = Color(0xFF9A6A14);
  static const _water = Color(0xFF0E7490);
  static const _mat = Color(0xFF6B3FA0);
  static const _iron = Color(0xFF48525C);
  static const _calm = Color(0xFF28705F);

  static const _padel = SportVisual(Symbols.padel, _blue, CourtKind.padel);
  static const _tennis =
      SportVisual(Symbols.sports_tennis, _clay, CourtKind.tennis);
  static const _football =
      SportVisual(Symbols.sports_soccer, _pitch, CourtKind.football);
  static const _basketball =
      SportVisual(Symbols.sports_basketball, _wood, CourtKind.basketball);
  static const _volleyball =
      SportVisual(Symbols.sports_volleyball, _sand, CourtKind.volleyball);
  static const _swimming = SportVisual(Symbols.pool, _water, CourtKind.pool);
  static const _yoga =
      SportVisual(Symbols.self_improvement, _calm, CourtKind.mat);
  static const _martial =
      SportVisual(Symbols.sports_martial_arts, _mat, CourtKind.mat);
  static const _boxing = SportVisual(Symbols.sports_mma, _mat, CourtKind.mat);
  static const _gymnastics =
      SportVisual(Symbols.sports_gymnastics, _mat, CourtKind.mat);
  static const _fitness =
      SportVisual(Symbols.fitness_center, _iron, CourtKind.plain);
  static const _cardio =
      SportVisual(Symbols.cardio_load, _iron, CourtKind.plain);
  static const _spa = SportVisual(Symbols.spa, _calm, CourtKind.plain);
  static const unknown =
      SportVisual(Symbols.sports, Palette.inkSoft, CourtKind.plain);

  static const _byId = <int, SportVisual>{
    1: SportVisual(Symbols.target, _pitch, CourtKind.plain),
    2: _swimming,
    3: _fitness,
    4: _football,
    5: _basketball,
    6: _volleyball,
    7: _yoga,
    10: _martial,
    11: _gymnastics,
    12: _boxing,
    13: _martial,
    14: _martial,
    16: _tennis,
    17: _padel,
    18: SportVisual(Symbols.bolt, _iron, CourtKind.plain),
    19: _boxing,
    20: SportVisual(Symbols.exercise, _iron, CourtKind.plain),
    21: SportVisual(Symbols.videocam, _iron, CourtKind.plain),
    22: SportVisual(Symbols.nutrition, _calm, CourtKind.plain),
    23: _swimming,
    24: SportVisual(Symbols.chess, _iron, CourtKind.plain),
    25: SportVisual(Symbols.water_drop, _water, CourtKind.pool),
    26: SportVisual(Symbols.extension, _mat, CourtKind.plain),
    27: _fitness,
    28: SportVisual(Symbols.monitor_weight, _iron, CourtKind.plain),
    29: SportVisual(Symbols.exercise, _iron, CourtKind.plain),
    30: SportVisual(Symbols.person_celebrate, _iron, CourtKind.plain),
    31: _cardio,
    32: _boxing,
    33: _boxing,
    34: _yoga,
    35: SportVisual(Symbols.music_note, _mat, CourtKind.mat),
    36: SportVisual(Symbols.weight, _iron, CourtKind.plain),
    37: _gymnastics,
    38: _swimming,
    39: SportVisual(Symbols.sauna, _calm, CourtKind.plain),
    40: SportVisual(Symbols.massage, _calm, CourtKind.plain),
    41: SportVisual(Symbols.physical_therapy, _calm, CourtKind.plain),
    42: SportVisual(Symbols.hot_tub, _calm, CourtKind.plain),
    43: _spa,
    44: SportVisual(Symbols.ac_unit, _water, CourtKind.plain),
    45: SportVisual(Symbols.nutrition, _calm, CourtKind.plain),
    46: _yoga,
  };

  // The first match wins, so narrower words come first.
  static const _byWord = <(List<String>, SportVisual)>[
    (['padel', 'paddle', 'بادل'], _padel),
    (['volley', 'طائرة'], _volleyball),
    (['basket', 'سلة'], _basketball),
    (['football', 'soccer', 'قدم', 'خماسي'], _football),
    (['tennis', 'squash', 'تنس', 'اسكواش'], _tennis),
    (['swim', 'aqua', 'pool', 'سباح', 'مائي'], _swimming),
    (['yoga', 'pilates', 'meditat', 'يوجا', 'بيلاتس'], _yoga),
    (['box', 'mma', 'muay', 'ملاكم', 'بوكس'], _boxing),
    (
      [
        'karate',
        'judo',
        'taekwondo',
        'jitsu',
        'martial',
        'كاراتيه',
        'جودو',
        'قتال'
      ],
      _martial
    ),
    (['gymnast', 'جمباز'], _gymnastics),
    (['cardio', 'run', 'كارديو', 'جري'], _cardio),
    (['spa', 'سبا'], _spa),
    (['fit', 'gym', 'لياقة', 'جيم'], _fitness),
  ];

  static SportVisual of({int? id, String? name}) {
    final known = _byId[id];
    if (known != null) return known;
    final text = (name ?? '').toLowerCase();
    if (text.isEmpty) return unknown;
    for (final (words, visual) in _byWord) {
      if (words.any(text.contains)) return visual;
    }
    return unknown;
  }
}

/// A sport icon on a tile of its surface colour.
class SportBadge extends StatelessWidget {
  const SportBadge(this.visual, {super.key, this.size = 44});

  final SportVisual visual;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: visual.surface,
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Icon(visual.icon, size: size * .56, color: Colors.white),
      );
}
