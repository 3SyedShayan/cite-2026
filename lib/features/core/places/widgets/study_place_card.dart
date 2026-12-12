import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/widgets/category_badge.dart';
import 'package:detox/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:detox/shared/widgets/design/misc/app_badge.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

class StudyPlaceCard extends StatelessWidget {
  final StudyPlace place;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;
  final double? detoxAverageRating;
  final int? detoxReviewCount;
  final bool compact;

  const StudyPlaceCard({
    super.key,
    required this.place,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
    this.detoxAverageRating,
    this.detoxReviewCount,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final photoUrl = PlacesApiConfig.photoMediaUrl(
      place.photoName,
      maxWidthPx: 600,
    );
    final distanceLabel = DistanceCalculator.formatDistance(
      place.distanceMeters,
    );
    final displayRating = detoxAverageRating ?? place.googleRating;

    return AppTouch(
      onTap: onTap,
      child: Container(
        padding: Space.a.t12,
        decoration: BoxDecoration(
          color: AppTheme.c.specBackground,
          borderRadius: 16.radius(),
          border: Border.all(color: AppTheme.c.border, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PlaceThumbnail(
              category: place.category,
              photoUrl: photoUrl,
              size: compact ? 68 : 84,
            ),
            Space.x.t12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          place.name,
                          style: AppText.h3b.cl(AppTheme.c.text),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Space.x.t08,
                      AppIconButton(
                        icon: isFavourite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isFavourite
                            ? AppTheme.c.error
                            : AppTheme.c.subText,
                        iconSize: 18,
                        padding: Space.a.t04,
                        tooltip: isFavourite
                            ? 'Remove from favourites'
                            : 'Save to favourites',
                        onTap: onToggleFavourite,
                      ),
                    ],
                  ),
                  Space.y.t04,
                  Row(
                    children: [
                      CategoryBadge(category: place.category, compact: true),
                      Space.x.t08,
                      AppBadge(
                        label: distanceLabel,
                        icon: Icons.near_me_rounded,
                        variant: AppBadgeVariant.neutral,
                      ),
                    ],
                  ),
                  Space.y.t08,
                  Text(
                    place.address,
                    style: AppText.b2.cl(AppTheme.c.subText),
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!compact) ...[
                    Space.y.t08,
                    Row(
                      children: [
                        if (displayRating != null) ...[
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppTheme.c.warning,
                          ),
                          Space.x.t04,
                          Text(
                            displayRating.toStringAsFixed(1),
                            style: AppText.b2b.cl(AppTheme.c.text),
                          ),
                          if (detoxReviewCount != null &&
                              detoxReviewCount! > 0) ...[
                            Space.x.t04,
                            Text(
                              '($detoxReviewCount)',
                              style: AppText.l1.cl(AppTheme.c.subText),
                            ),
                          ] else if (place.googleRatingCount != null) ...[
                            Space.x.t04,
                            Text(
                              '(${place.googleRatingCount})',
                              style: AppText.l1.cl(AppTheme.c.subText),
                            ),
                          ],
                          Space.x.t12,
                        ],
                        if (place.isOpenNow != null)
                          Text(
                            place.isOpenNow! ? 'Open now' : 'Closed',
                            style: AppText.l1b.cl(
                              place.isOpenNow!
                                  ? AppTheme.c.success
                                  : AppTheme.c.error,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceThumbnail extends StatelessWidget {
  final StudyPlaceCategory category;
  final String? photoUrl;
  final double size;

  const _PlaceThumbnail({
    required this.category,
    required this.photoUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final (bgColor, icon) = switch (category) {
      StudyPlaceCategory.library => (
        AppTheme.c.primary.withValues(alpha: 0.1),
        Icons.local_library_rounded,
      ),
      StudyPlaceCategory.studyCentre => (
        AppTheme.c.accent.withValues(alpha: 0.14),
        Icons.menu_book_rounded,
      ),
      StudyPlaceCategory.cafe => (
        AppTheme.c.warning.withValues(alpha: 0.12),
        Icons.local_cafe_rounded,
      ),
    };
    final iconColor = switch (category) {
      StudyPlaceCategory.library => AppTheme.c.primary,
      StudyPlaceCategory.studyCentre => AppTheme.c.accent,
      StudyPlaceCategory.cafe => AppTheme.c.warning,
    };

    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: 12.radius(),
      ),
      child: Icon(icon, size: size * 0.42, color: iconColor),
    );

    if (photoUrl == null) return placeholder;

    return ClipRRect(
      borderRadius: 12.radius(),
      child: CachedNetworkImage(
        imageUrl: photoUrl!,
        httpHeaders: PlacesApiConfig.photoHeaders,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: 600,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}
