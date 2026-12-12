part of '../places.dart';

class _PlacesMap extends StatelessWidget {
  final List<StudyPlace> places;
  final UserLocation userLocation;
  final StudyPlace? selectedPlace;
  final bool hasActiveFilter;
  final VoidCallback onClearFilters;
  final VoidCallback onRefresh;
  final Widget Function(
    BuildContext context,
    List<StudyPlace> places,
    UserLocation userLocation,
  )? customMapBuilder;

  const _PlacesMap({
    super.key,
    required this.places,
    required this.userLocation,
    required this.selectedPlace,
    required this.hasActiveFilter,
    required this.onClearFilters,
    required this.onRefresh,
    this.customMapBuilder,
  });

  double _hueForCategory(StudyPlaceCategory category) => switch (category) {
    StudyPlaceCategory.library => BitmapDescriptor.hueViolet,
    StudyPlaceCategory.studyCentre => BitmapDescriptor.hueGreen,
    StudyPlaceCategory.cafe => BitmapDescriptor.hueOrange,
  };

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    if (customMapBuilder != null) {
      return customMapBuilder!(context, places, userLocation);
    }

    if (!PlacesApiConfig.hasApiKey) {
      return AppEmptyState(
        icon: Icons.map_outlined,
        title: 'Map requires API configuration',
        subtitle:
            'Launch the app with --dart-define-from-file=.env.local.json to enable Google Maps.',
        actionLabel: 'Switch to List View',
        actionIcon: Icons.view_list_rounded,
        onAction: () =>
            PlacesCubit.c(context).setViewMode(PlacesViewMode.list),
      );
    }

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('user_nust_anchor'),
        position: LatLng(userLocation.lat, userLocation.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(
          title: '${userLocation.label} (You)',
          snippet: userLocation.subtitle,
        ),
      ),
      ...places.map(
        (place) => Marker(
          markerId: MarkerId(place.id),
          position: LatLng(place.lat, place.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _hueForCategory(place.category),
          ),
          infoWindow: InfoWindow(
            title: place.name,
            snippet: place.category.label,
          ),
          onTap: () => PlacesCubit.c(context).selectMapPlace(place.id),
        ),
      ),
    };

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(userLocation.lat, userLocation.lng),
            zoom: 14.5,
          ),
          markers: markers,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          onMapCreated: (controller) => screenState.mapController = controller,
          onTap: (_) => PlacesCubit.c(context).selectMapPlace(null),
        ),
        Positioned(
          top: SpaceToken.t12,
          right: SpaceToken.t16,
          child: AppIconButton(
            icon: Icons.my_location_rounded,
            tooltip: 'Center on ${userLocation.label}',
            color: AppTheme.c.specBackground,
            iconColor: AppTheme.c.primary,
            onTap: () => screenState.recenterOnNust(userLocation),
          ),
        ),
        if (places.isEmpty)
          Positioned(
            left: SpaceToken.t16,
            right: SpaceToken.t16,
            bottom: SpaceToken.t16,
            child: _MapEmptyBanner(
              hasActiveFilter: hasActiveFilter,
              onClearFilters: onClearFilters,
              onRefresh: onRefresh,
            ),
          )
        else if (selectedPlace != null)
          Positioned(
            left: SpaceToken.t16,
            right: SpaceToken.t16,
            bottom: SpaceToken.t16,
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, favState) {
                return BlocBuilder<ReviewsCubit, ReviewsState>(
                  builder: (context, reviewsState) {
                    return StudyPlaceCard(
                      place: selectedPlace!,
                      compact: true,
                      isFavourite: favState.isFavourite(selectedPlace!.id),
                      detoxAverageRating: reviewsState.averageRatingFor(
                        selectedPlace!.id,
                      ),
                      detoxReviewCount: reviewsState.reviewCountFor(
                        selectedPlace!.id,
                      ),
                      onTap: () => AppRoutes.placeDetail.push(
                        context,
                        arguments: selectedPlace!,
                      ),
                      onToggleFavourite: () => screenState.toggleFavourite(
                        context,
                        selectedPlace!,
                      ),
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

class _MapEmptyBanner extends StatelessWidget {
  final bool hasActiveFilter;
  final VoidCallback onClearFilters;
  final VoidCallback onRefresh;

  const _MapEmptyBanner({
    required this.hasActiveFilter,
    required this.onClearFilters,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground.withValues(alpha: 0.96),
        borderRadius: 16.radius(),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 24,
            color: AppTheme.c.subText,
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasActiveFilter
                      ? 'No matching study spots'
                      : 'No study places found nearby',
                  style: AppText.b2b.cl(AppTheme.c.text),
                ),
                Space.y.t04,
                Text(
                  hasActiveFilter
                      ? 'Clear filters to see all nearby spots.'
                      : 'Try refreshing to search this area again.',
                  style: AppText.l1.cl(AppTheme.c.subText),
                ),
              ],
            ),
          ),
          Space.x.t08,
          AppButton(
            label: hasActiveFilter ? 'Clear' : 'Refresh',
            style: .creamy,
            size: .small,
            onTap: hasActiveFilter ? onClearFilters : onRefresh,
          ),
        ],
      ),
    );
  }
}
