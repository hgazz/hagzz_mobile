import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class ProfileMenuItemWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final Widget? trailing;
  final bool danger;

  const ProfileMenuItemWidget(
      {super.key,
      required this.title,
      required this.icon,
      required this.onTap,
      this.trailing,
      this.onLongPress,
      this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? Palette.danger : Palette.ink;
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, size: 24, color: color),
      title: Text(context.t(title),
          style:
              appFont(fontSize: 15, fontWeight: FontWeight.w500, color: color)),
      trailing: trailing ??
          (danger
              ? null
              : Icon(
                  context.isArabic
                      ? Symbols.chevron_left
                      : Symbols.chevron_right,
                  size: 22,
                  color: Palette.inkSoft)),
    );
  }
}

/// Menu lines that belong together.
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: Palette.paper,
          borderRadius: BorderRadius.circular(Corner.card),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      );
}
