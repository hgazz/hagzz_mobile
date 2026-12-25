import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HeaderWidget extends StatelessWidget {
  final void Function() backOnPressed;
  final void Function()? trailingOnPressed;
  final String? trailingIcon;
  final Widget? trailing;
  final String title;
  final bool? isShowBack;
  final double? titleFontSize;
  final FontWeight? titleFontWeight;

  const HeaderWidget(
      {super.key,
      required this.backOnPressed,
      required this.title,
      this.trailingOnPressed,
      this.trailingIcon,
      this.trailing,
      this.isShowBack = true,
      this.titleFontSize,
      this.titleFontWeight});

  @override
  Widget build(BuildContext context) {
    // assert if trailing on pressed sent then trailing icon should not be null
    if (trailingOnPressed != null) {
      assert(trailingIcon != null && trailingIcon!.isNotEmpty,
          'trailingIcon should not be null or empty if trailingOnPressed is used');
    }
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          if (isShowBack ?? true)
            BackButton(onPressed: backOnPressed)
          else
            const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title.isEmpty ? '' : title.tr(context: context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appFont(
                      fontSize: titleFontSize ?? 20,
                      fontWeight: titleFontWeight ?? FontWeight.w700,
                      color: Palette.ink)),
            ),
          ),
          if (trailingIcon != null)
            IconButton(
                onPressed: trailingOnPressed,
                icon: SvgPicture.asset(trailingIcon!)),
          if (trailing != null) trailing!,
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
