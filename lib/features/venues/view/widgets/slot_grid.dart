import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/features/venues/model/venue_models.dart';
import 'package:flutter/material.dart';

/// Start times of one day, grouped by part of the day.
class SlotGrid extends StatelessWidget {
  const SlotGrid(
      {super.key,
      required this.slots,
      required this.selection,
      required this.onSelected});

  final List<CourtSlot> slots;
  final SlotSelection? selection;
  final ValueChanged<int> onSelected;

  String _part(CourtSlot slot) {
    final hour = slot.startsAt.hour;
    if (!DateUtils.isSameDay(slot.startsAt, slots.first.startsAt)) {
      return 'night';
    }
    return hour < 12
        ? 'morning'
        : hour < 17
            ? 'afternoon'
            : 'evening';
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<int>>{};
    for (var i = 0; i < slots.length; i++) {
      if (slots[i].status == SlotStatus.past) continue;
      groups.putIfAbsent(_part(slots[i]), () => []).add(i);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(:key, :value) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(context.t('court.$key'),
                style: appFont(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Palette.inkSoft)),
          ),
          LayoutBuilder(builder: (context, box) {
            final columns = box.maxWidth > 520 ? 6 : 4;
            final width = (box.maxWidth - 8 * (columns - 1)) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final index in value)
                  SizedBox(
                      width: width.floorToDouble(),
                      height: 46,
                      child: _slot(context, index)),
              ],
            );
          }),
        ],
      ],
    );
  }

  Widget _slot(BuildContext context, int index) {
    final slot = slots[index];
    final picked = selection?.contains(index) ?? false;
    final time = Formats(context).time(slot.startsAt);
    return Semantics(
      button: slot.isAvailable,
      enabled: slot.isAvailable,
      selected: picked,
      label: slot.isAvailable ? time : '$time, ${context.t('court.booked')}',
      excludeSemantics: true,
      child: Material(
        key: ValueKey('slot-${slot.startsAt.toIso8601String()}'),
        color: picked
            ? Palette.lemon
            : slot.isAvailable
                ? Palette.paper
                : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.chip),
          side: BorderSide(
              color: picked
                  ? Palette.lemon
                  : slot.isAvailable
                      ? const Color(0xFFCDD2CD)
                      : Palette.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: slot.isAvailable ? () => onSelected(index) : null,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(time,
                  style: appFont(
                      fontSize: 14,
                      fontWeight:
                          slot.isAvailable ? FontWeight.w600 : FontWeight.w400,
                      color: slot.isAvailable
                          ? Palette.ink
                          : const Color(0xFF8A908C),
                      decoration: slot.isAvailable
                          ? null
                          : TextDecoration.lineThrough)),
            ),
          ),
        ),
      ),
    );
  }
}
