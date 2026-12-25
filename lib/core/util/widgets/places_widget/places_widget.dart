import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/formats.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/features/home/view/widgets/academy_card.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:bookit/core/util/models/local_models/details_data_model/details_data_model.dart';
import '../../models/local_models/place_coach_model/place_coach_model.dart';

/// An academy (it has followers) or a coach (who has a rating) in a list.
class PlacesWidget extends StatelessWidget {
  final PlaceCoachModel? data;
  final bool isVertical;

  const PlacesWidget({super.key, required this.data, required this.isVertical});

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    if (data == null) return const LoadingBlock(height: 84);
    final isAcademy = data.following != null;
    final sports = data.department;
    final followers = int.tryParse(data.following ?? '') ?? 0;
    return SizedBox(
      width:
          isVertical ? double.infinity : MediaQuery.sizeOf(context).width * .85,
      child: Surface(
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.pushNamed(
            context,
            isAcademy
                ? RouteConstants.academyProfile
                : RouteConstants.coachProfile,
            arguments: DetailsDataModel(id: data.id, name: data.name)),
        child: Row(
          children: [
            AcademyLogo(
                url: data.image,
                sport: SportVisual.of(name: sports.split(',').first.trim())),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appFont(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Palette.ink)),
                  if (sports.isNotEmpty)
                    Text(sports,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appFont(fontSize: 13, color: Palette.inkSoft)),
                  if (isAcademy && followers > 0)
                    Text(
                        context
                            .t('training.followers', {'count': '$followers'}),
                        style: appFont(fontSize: 13, color: Palette.inkSoft)),
                ],
              ),
            ),
            if (!isAcademy && (double.tryParse(data.rate ?? '') ?? 0) > 0) ...[
              const Icon(Symbols.star, fill: 1, size: 18, color: Palette.leaf),
              const SizedBox(width: 4),
              Text(data.rate!,
                  style: appFont(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Palette.ink)),
            ],
          ],
        ),
      ),
    );
  }
}
