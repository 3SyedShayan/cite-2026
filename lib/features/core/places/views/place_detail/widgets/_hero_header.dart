part of '../place_detail.dart';

class _HeroHeader extends StatelessWidget {
  final StudyPlace place;

  const _HeroHeader({required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);
    final photoUrl = PlacesApiConfig.photoMediaUrl(
      place.photoName,
      maxWidthPx: 1080,
    );
    final (accentBg, icon) = switch (place.category) {
      StudyPlaceCategory.library => (
        AppTheme.c.primary,
        Icons.local_library_rounded,
      ),
      StudyPlaceCategory.studyCentre => (
        AppTheme.c.accent,
        Icons.menu_book_rounded,
      ),
      StudyPlaceCategory.cafe => (
        AppTheme.c.warning,
        Icons.local_cafe_rounded,
      ),
    };

    final fallbackBanner = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentBg.withValues(alpha: 0.25),
            accentBg.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 56,
          color: accentBg.withValues(alpha: 0.65),
        ),
      ),
    );

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photoUrl != null)
            CachedNetworkImage(
              imageUrl: photoUrl,
              httpHeaders: PlacesApiConfig.photoHeaders,
              fit: BoxFit.cover,
              memCacheWidth: 1080,
              placeholder: (_, _) => fallbackBanner,
              errorWidget: (_, _, _) => fallbackBanner,
            )
          else
            fallbackBanner,
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.4),
                  Colors.transparent,
                  AppTheme.c.background.withValues(alpha: 0.4),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: Space.h.t20 + Space.t.t12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppBackButton(),
                  BlocBuilder<FavouritesCubit, FavouritesState>(
                    builder: (context, favState) {
                      final isFav = favState.isFavourite(place.id);
                      return AppIconButton(
                        icon: isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isFav ? AppTheme.c.error : AppTheme.c.text,
                        color: AppTheme.c.specBackground.withValues(
                          alpha: 0.92,
                        ),
                        tooltip: isFav
                            ? 'Remove from favourites'
                            : 'Save to favourites',
                        onTap: () => screenState.toggleFavourite(context),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
