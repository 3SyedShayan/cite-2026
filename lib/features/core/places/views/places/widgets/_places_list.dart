part of '../places.dart';

class _PlacesList extends StatelessWidget {
  final PlacesState state;

  const _PlacesList({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);
    final filtered = state.filteredPlaces;
    final hasActiveFilter =
        state.selectedCategory != null || state.searchQuery.trim().isNotEmpty;

    if (filtered.isEmpty) {
      final remoteSearchReturnedEmpty =
          state.lastRemoteSearchQuery != null &&
          state.lastRemoteSearchQuery == state.searchQuery.trim() &&
          state.lastRemoteSearchResultCount == 0;

      return RefreshIndicator(
        onRefresh: () => screenState.onRefresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: Space.h.t20,
          children: [
            Space.y.t32,
            AppEmptyState(
              icon: Icons.search_off_rounded,
              title: hasActiveFilter
                  ? 'No matching study spots'
                  : 'No study places found nearby',
              subtitle: remoteSearchReturnedEmpty
                  ? 'No libraries, study centres, or cafés matched "${state.lastRemoteSearchQuery}" on Google Places. Try another term or clear filters.'
                  : hasActiveFilter
                  ? 'Try clearing filters or press search on the keyboard to query Google Places directly.'
                  : 'We could not find libraries, study centres, or cafés in this radius right now.',
              actionLabel: hasActiveFilter ? 'Clear Filters' : 'Refresh',
              actionIcon: hasActiveFilter
                  ? Icons.filter_alt_off_rounded
                  : Icons.refresh_rounded,
              onAction: hasActiveFilter
                  ? () => screenState.clearAllFilters(context)
                  : () => screenState.onRefresh(context),
            ),
          ],
        ),
      );
    }

    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, favState) {
        return BlocBuilder<ReviewsCubit, ReviewsState>(
          builder: (context, reviewsState) {
            return RefreshIndicator(
              onRefresh: () => screenState.onRefresh(context),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: Space.h.t20 + Space.v.t08 + Space.b.t24,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => Space.y.t12,
                itemBuilder: (context, index) {
                  final place = filtered[index];
                  return StudyPlaceCard(
                    place: place,
                    isFavourite: favState.isFavourite(place.id),
                    detoxAverageRating: reviewsState.averageRatingFor(place.id),
                    detoxReviewCount: reviewsState.reviewCountFor(place.id),
                    onTap: () => AppRoutes.placeDetail.push(
                      context,
                      arguments: place,
                    ),
                    onToggleFavourite: () =>
                        screenState.toggleFavourite(context, place),
                  ).withBottomAnimation();
                },
              ),
            );
          },
        );
      },
    );
  }
}
