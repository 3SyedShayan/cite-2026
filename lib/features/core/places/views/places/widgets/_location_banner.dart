part of '../places.dart';

class _LocationBanner extends StatelessWidget {
  final UserLocation location;
  final bool isCached;

  const _LocationBanner({
    required this.location,
    required this.isCached,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Padding(
      padding: Space.h.t20,
      child: Container(
        padding: Space.sym(SpaceToken.t12, SpaceToken.t08),
        decoration: BoxDecoration(
          color: AppTheme.c.specBackground,
          borderRadius: 12.radius(),
          border: Border.all(color: AppTheme.c.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: Space.a.t04,
              decoration: BoxDecoration(
                color: AppTheme.c.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_rounded,
                size: 16,
                color: AppTheme.c.primary,
              ),
            ),
            Space.x.t08,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.label,
                    style: AppText.b2b.cl(AppTheme.c.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    location.isPinnedToNust
                        ? '${NustLocationConfig.dmsDisplay} • ${location.subtitle ?? ''}'
                        : (location.subtitle ?? ''),
                    style: AppText.l1.cl(AppTheme.c.subText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isCached) ...[
              Space.x.t08,
              const AppBadge(
                label: 'Cached',
                variant: AppBadgeVariant.warning,
                showDot: true,
              ),
            ],
            Space.x.t08,
            AppTouch(
              onTap: () => PlacesCubit.c(context).refreshCurrentLocationPlaces(
                forceRefresh: true,
              ),
              child: Padding(
                padding: Space.a.t04,
                child: Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppTheme.c.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
