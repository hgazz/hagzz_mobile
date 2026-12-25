import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shimmer/shimmer.dart';

/// Shown instead of a list that is empty, failed or needs an account. It always
/// says what to do next.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// The list could not be loaded.
  factory StatusView.error(BuildContext context, VoidCallback onRetry) =>
      StatusView(
        icon: Symbols.wifi_off,
        title: context.t('status.errorTitle'),
        message: context.t('status.errorMessage'),
        actionLabel: context.t('status.retry'),
        onAction: onRetry,
      );

  /// The screen needs an account.
  factory StatusView.signIn(BuildContext context,
          {required String title, required String message}) =>
      StatusView(
        icon: Symbols.account_circle,
        title: title,
        message: message,
        actionLabel: context.t('status.signIn'),
        onAction: () => Navigator.pushNamed(context, RouteConstants.enterPhone),
      );

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: Palette.ink, weight: 300),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: appFont(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Palette.ink)),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(message!,
                    textAlign: TextAlign.center,
                    style: appFont(fontSize: 14, color: Palette.inkSoft)),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: 20),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: Gap.page, end: 4),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appFont(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Palette.ink)),
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                    onPressed: onSeeAll,
                    child: Text(context.t('status.seeAll'))),
            ],
          ),
        ),
      );
}

/// The seven days of the week, starting on Saturday, with class days filled.
class WeekStrip extends StatelessWidget {
  const WeekStrip(this.days,
      {super.key,
      this.size = 28,
      this.on = Palette.lemon,
      this.off,
      this.offText = Palette.inkSoft});

  final Set<int> days;
  final double size;
  final Color on;
  final Color? off;
  final Color offText;

  static const _order = [6, 7, 1, 2, 3, 4, 5];
  static const _names = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  /// Weekday numbers (Monday is 1) from the day names the server sends.
  static Set<int> parse(Object? value) => {
        if (value is List)
          for (final day in value)
            if (_names.indexWhere('$day'.trim().toLowerCase().startsWith)
                case final index when index >= 0)
              index + 1,
      };

  @override
  Widget build(BuildContext context) {
    // 2024-01-01 was a Monday.
    final full = Formats(context);
    final labels = context.isArabic
        ? const {6: 'س', 7: 'ح', 1: 'ن', 2: 'ث', 3: 'ر', 4: 'خ', 5: 'ج'}
        : const {6: 'S', 7: 'S', 1: 'M', 2: 'T', 3: 'W', 4: 'T', 5: 'F'};
    return Semantics(
      label: [
        for (final day in _order)
          if (days.contains(day)) full.weekday(DateTime(2024, 1, day))
      ].join(', '),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final day in _order)
              Container(
                width: size,
                height: size,
                margin: EdgeInsetsDirectional.only(end: size * .16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: days.contains(day) ? on : off ?? Palette.chalk,
                ),
                child: Text(labels[day]!,
                    style: appFont(
                        fontSize: size * .44,
                        height: 1.1,
                        fontWeight: days.contains(day)
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: days.contains(day) ? Palette.ink : offText)),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small icon and a line of text.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text,
      {super.key, this.color = Palette.inkSoft, this.maxLines = 1});

  final IconData icon;
  final String text;
  final Color color;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(icon, size: 18, color: color)),
          const SizedBox(width: 6),
          Expanded(
              child: Text(text,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: appFont(fontSize: 13, color: color))),
        ],
      );
}

/// White surface for one item of a list.
class Surface extends StatelessWidget {
  const Surface(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
        color: Palette.paper,
        borderRadius: BorderRadius.circular(Corner.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key, this.height = 160, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: const Color(0xFFE4E6E4),
        highlightColor: const Color(0xFFF7F8F7),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
              color: Palette.paper,
              borderRadius: BorderRadius.circular(Corner.card)),
        ),
      );
}

class LoadingList extends StatelessWidget {
  const LoadingList({super.key, this.itemHeight = 168});

  final double itemHeight;

  @override
  Widget build(BuildContext context) => ListView.separated(
        padding: const EdgeInsets.all(Gap.page),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => LoadingBlock(height: itemHeight),
      );
}

/// Two or three choices next to each other, one selected.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs(
      {super.key,
      required this.values,
      required this.selected,
      required this.onChanged});

  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: const Color(0xFFE3E5E3),
            borderRadius: BorderRadius.circular(Corner.control)),
        child: Row(
          children: [
            for (final MapEntry(:key, :value) in values.entries)
              Expanded(
                child: Semantics(
                  selected: key == selected,
                  button: true,
                  child: Material(
                    color: key == selected ? Palette.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(Corner.chip),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Corner.chip),
                      onTap: () => onChanged(key),
                      child: Center(
                        child: Text(value,
                            style: appFont(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: key == selected
                                    ? Palette.paper
                                    : Palette.ink)),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Bar at the bottom of a detail screen with the price and the main action.
class ActionBarSurface extends StatelessWidget {
  const ActionBarSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Palette.paper,
          border: Border(top: BorderSide(color: Palette.line)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: child),
        ),
      );
}

/// Bottom sheet that is as tall as its content.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                      color: Palette.line,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              builder(context),
            ],
          ),
        ),
      ),
    );

/// The photo of a person, or a plain figure while there is none.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar(this.url,
      {super.key, this.radius = 24, this.color = Palette.lemonSoft});

  final String? url;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final address = url ?? '';
    final hasPhoto = address.startsWith('http') && !address.endsWith('.svg');
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      foregroundImage: hasPhoto ? NetworkImage(address) : null,
      onForegroundImageError: hasPhoto ? (_, __) {} : null,
      child: Icon(Symbols.person, size: radius * 1.1, color: Palette.ink),
    );
  }
}
