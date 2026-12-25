import 'package:bookit/core/design/app_theme.dart';
import 'package:bookit/features/home/model/home_response_model/home_response_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Announcements of the admins, shown whole: the frame has the shape of the
/// brand artwork (1858 × 846) and pictures of another shape are never cut.
class SliderWidget extends StatefulWidget {
  const SliderWidget(this.banners, {super.key});

  final List<Banners> banners;

  @override
  State<SliderWidget> createState() => _SliderWidgetState();
}

class _SliderWidgetState extends State<SliderWidget> {
  int _index = 0;
  final _broken = <int?>{};

  @override
  Widget build(BuildContext context) {
    final banners = [
      for (final banner in widget.banners)
        if ((banner.logo ?? '').isNotEmpty && !_broken.contains(banner.id))
          banner
    ];
    if (banners.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          height: (MediaQuery.sizeOf(context).width - 32) * 846 / 1858,
          child: PageView.builder(
            itemCount: banners.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Corner.card),
                child: ColoredBox(
                  color: Palette.paper,
                  child: CachedNetworkImage(
                    imageUrl: banners[index].logo!,
                    fit: BoxFit.contain,
                    errorWidget: (_, __, ___) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() => _broken.add(banners[index].id));
                        }
                      });
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _index ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                      color:
                          i == _index ? Palette.ink : const Color(0xFFC4C8C4),
                      borderRadius: BorderRadius.circular(4)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
