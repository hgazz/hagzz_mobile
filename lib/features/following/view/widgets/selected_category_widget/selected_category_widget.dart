import 'package:bookit/features/following/model/category_enum.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/util/constants/app_strings/app_strings.dart';
import 'package:bookit/features/following/view_model/following_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SelectedCategoryWidget extends StatelessWidget {
  const SelectedCategoryWidget({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FollowingCubit, FollowingState>(
        builder: (context, _) {
          final cubit = FollowingCubit.get(context);
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedTabs<FollowingCategory>(
              values: {
                FollowingCategory.places: context.t(AppStrings.places),
                FollowingCategory.coaches: context.t(AppStrings.coaches),
              },
              selected: cubit.selectedCategory,
              onChanged: (tab) => cubit.changeSelectedCategory(category: tab),
            ),
          );
        },
      );
}
