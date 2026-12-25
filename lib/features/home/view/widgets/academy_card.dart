import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/core/design/app_type.dart';
import 'package:bookit/core/design/components.dart';
import 'package:bookit/core/design/sport_visuals.dart';
import 'package:bookit/core/helper/router/rout_constants.dart';
import 'package:bookit/core/util/models/local_models/details_data_model/details_data_model.dart';
import 'package:bookit/features/home/model/home_response_model/home_response_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AcademyCard extends StatelessWidget {
  const AcademyCard(this.academy, {super.key, this.width = 248});

  final AcademiesAndRelatedSports academy;
  final double width;

  @override
  Widget build(BuildContext context) {
    final sports = academy.sports ?? const [];
    return SizedBox(
      width: width,
      child: Surface(
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.pushNamed(context, RouteConstants.academyProfile,
            arguments: DetailsDataModel(
                id: academy.id ?? 0, name: academy.commercialName ?? '')),
        child: Row(
          children: [
            AcademyLogo(
                url: academy.logo,
                sport: sports.isEmpty
                    ? SportVisual.unknown
                    : SportVisual.of(
                        id: sports.first.id, name: sports.first.name)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(academy.commercialName ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appFont(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Palette.ink)),
                  if (sports.isNotEmpty)
                    Text(sports.map((sport) => sport.name).nonNulls.join('، '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appFont(fontSize: 13, color: Palette.inkSoft)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The logo of an academy, or its sport while it has not uploaded one: the
/// server answers with the same drawing for every academy without a logo.
class AcademyLogo extends StatelessWidget {
  const AcademyLogo(
      {super.key, required this.url, required this.sport, this.size = 56});

  final String? url;
  final SportVisual sport;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = SportBadge(sport, size: size);
    final address = url ?? '';
    if (address.isEmpty || address.endsWith('.svg')) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * .3),
      child: CachedNetworkImage(
          imageUrl: address,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => fallback,
          errorWidget: (_, __, ___) => fallback),
    );
  }
}
