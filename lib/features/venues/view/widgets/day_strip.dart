import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:flutter/material.dart';

/// The days that can be booked, starting today.
class DayStrip extends StatelessWidget {
  const DayStrip(
      {super.key,
      required this.today,
      required this.daysAhead,
      required this.selected,
      required this.onSelected});

  final DateTime today;
  final int daysAhead;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final formats = Formats(context);
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Gap.page),
        itemCount: daysAhead + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = DateTime(today.year, today.month, today.day + index);
          final active = DateUtils.isSameDay(day, selected);
          final color = active ? Palette.paper : Palette.ink;
          return Semantics(
            selected: active,
            button: true,
            label: formats.fullDay(day),
            excludeSemantics: true,
            child: Material(
              color: active ? Palette.ink : Palette.paper,
              borderRadius: BorderRadius.circular(Corner.control),
              child: InkWell(
                borderRadius: BorderRadius.circular(Corner.control),
                onTap: () => onSelected(day),
                child: SizedBox(
                  width: 58,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            index == 0
                                ? context.t('status.today')
                                : formats.weekday(day),
                            style: appFont(
                                fontSize: 12, height: 1.3, color: color)),
                        Text(formats.day(day),
                            style: appFont(
                                fontSize: 20,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                                color: color)),
                        Text(formats.month(day),
                            style: appFont(
                                fontSize: 11, height: 1.3, color: color)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
