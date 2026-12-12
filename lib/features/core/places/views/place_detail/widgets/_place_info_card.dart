part of '../place_detail.dart';

class _PlaceInfoCard extends StatelessWidget {
  final StudyPlace place;

  const _PlaceInfoCard({required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context, true);
    final distanceLabel = DistanceCalculator.formatDistance(
      place.distanceMeters,
    );

    return Container(
      padding: Space.a.t20,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: 18.radius(),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(category: place.category),
              Space.x.t08,
              AppBadge(
                label: '$distanceLabel away',
                icon: Icons.near_me_rounded,
                variant: AppBadgeVariant.neutral,
              ),
              const Spacer(),
              if (place.isOpenNow != null)
                AppBadge(
                  label: place.isOpenNow! ? 'Open' : 'Closed',
                  variant: place.isOpenNow!
                      ? AppBadgeVariant.success
                      : AppBadgeVariant.error,
                  showDot: true,
                ),
            ],
          ),
          Space.y.t12,
          Text(place.name, style: AppText.h2b.cl(AppTheme.c.text)),
          Space.y.t08,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppTheme.c.subText,
              ),
              Space.x.t08,
              Expanded(
                child: Text(
                  place.address,
                  style: AppText.b2.cl(AppTheme.c.subText),
                ),
              ),
            ],
          ),
          if (place.weekdayHours.isNotEmpty) ...[
            Space.y.t12,
            InkWell(
              onTap: screenState.toggleHours,
              borderRadius: 8.radius(),
              child: Padding(
                padding: Space.v.t04,
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: AppTheme.c.primary,
                    ),
                    Space.x.t08,
                    Text(
                      'Opening Hours',
                      style: AppText.b2b.cl(AppTheme.c.primary),
                    ),
                    const Spacer(),
                    Icon(
                      screenState.hoursExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 18,
                      color: AppTheme.c.primary,
                    ),
                  ],
                ),
              ),
            ),
            if (screenState.hoursExpanded)
              Padding(
                padding: Space.t.t08,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: place.weekdayHours
                      .map(
                        (line) => Padding(
                          padding: Space.b.t04,
                          child: Text(
                            line,
                            style: AppText.b2.cl(AppTheme.c.subText),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
          Space.y.t16,
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Directions',
                  icon: Icons.directions_rounded,
                  style: .primary,
                  size: .small,
                  mainAxisSize: .max,
                  onTap: screenState.openDirections,
                ),
              ),
              if (place.websiteUri != null && place.websiteUri!.isNotEmpty) ...[
                Space.x.t08,
                AppIconButton(
                  icon: Icons.language_rounded,
                  tooltip: 'Open Website',
                  onTap: screenState.openWebsite,
                ),
              ],
              if (place.phoneNumber != null &&
                  place.phoneNumber!.isNotEmpty) ...[
                Space.x.t08,
                AppIconButton(
                  icon: Icons.call_rounded,
                  tooltip: 'Call',
                  onTap: screenState.callPhone,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
