import 'package:bookit/features/on_boarding/model/local_model/on_boarding_object.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/util/constants/app_colors/app_colors.dart';
import '../../../../core/util/widgets/text_widgets/custom_text_widget.dart';

class PageViewWidget extends StatelessWidget {
  final OnBoardingObject object;

  const PageViewWidget({super.key, required this.object});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: SvgPicture.asset(object.path)),
        const SizedBox(height: 24),
        CustomTextWidget(
          text: object.title,
          textAlign: TextAlign.center,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.black,
          maxLine: 2,
        ),
        const SizedBox(height: 6),
        CustomTextWidget(
          text: object.description,
          fontSize: 15,
          textAlign: TextAlign.center,
          fontWeight: FontWeight.normal,
          color: AppColors.textGreyColor,
          maxLine: 5,
        ),
      ],
    );
  }
}
