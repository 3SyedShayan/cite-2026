import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';
import 'package:detox/features/core/places/widgets/study_place_card.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      child: Container(
        decoration: BoxDecoration(gradient: AppTheme.c.screenGradient),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader.page(
                title: 'My Favourites',
                subtitle: 'Saved study spots — available offline',
              ),
              Expanded(
                child: BlocBuilder<PlacesCubit, PlacesState>(
                  buildWhen: (a, b) => a.userLocation != b.userLocation,
                  builder: (context, placesState) {
                    final originLat =
                        placesState.userLocation?.lat ??
                        NustLocationConfig.latitude;
                    final originLng =
                        placesState.userLocation?.lng ??
                        NustLocationConfig.longitude;

                    return BlocBuilder<FavouritesCubit, FavouritesState>(
                      builder: (context, favState) {
                        return BlocBuilder<ReviewsCubit, ReviewsState>(
                          builder: (context, reviewsState) {
                            if (favState.fetch.isLoading &&
                                favState.items.isEmpty) {
                              return AnimatedSwitcher(
                                duration: AppProps.medium,
                                child: const _FavouritesShimmer(
                                  key: ValueKey('fav_shimmer'),
                                ),
                              );
                            }

                            if (favState.fetch.isFailed &&
                                favState.items.isEmpty) {
                              return AppEmptyState(
                                icon: Icons.cloud_off_rounded,
                                title: 'Could not load favourites',
                                subtitle: favState.fetch.errorMessage,
                                actionLabel: 'Retry',
                                actionIcon: Icons.refresh_rounded,
                                onAction: () =>
                                    FavouritesCubit.c(context).retry(),
                              );
                            }

                            if (favState.items.isEmpty) {
                              return AnimatedSwitcher(
                                duration: AppProps.medium,
                                child: AppEmptyState(
                                  key: const ValueKey('fav_empty'),
                                  icon: Icons.favorite_border_rounded,
                                  title: 'No favourite places yet',
                                  subtitle:
                                      'Tap the heart icon on any library, study centre, or café to save it for quick offline access.',
                                  actionLabel: 'Browse Study Places',
                                  actionIcon: Icons.explore_rounded,
                                  onAction: () => Navigator.of(context).pop(),
                                ),
                              );
                            }

                            return AnimatedSwitcher(
                              duration: AppProps.medium,
                              child: ListView.separated(
                                key: const ValueKey('fav_list'),
                                padding: Space.h.t20 + Space.v.t12,
                                itemCount: favState.items.length,
                                separatorBuilder: (_, _) => Space.y.t12,
                                itemBuilder: (context, index) {
                                  final fav = favState.items[index];
                                  final distance =
                                      DistanceCalculator.metersBetween(
                                        originLat,
                                        originLng,
                                        fav.lat,
                                        fav.lng,
                                      );
                                  final place = fav.toStudyPlace(
                                    distanceMeters: distance,
                                  );

                                  return StudyPlaceCard(
                                    place: place,
                                    isFavourite: true,
                                    detoxAverageRating: reviewsState
                                        .averageRatingFor(place.id),
                                    detoxReviewCount: reviewsState
                                        .reviewCountFor(place.id),
                                    onTap: () => AppRoutes.placeDetail.push(
                                      context,
                                      arguments: place,
                                    ),
                                    onToggleFavourite: () async {
                                      final cubit = FavouritesCubit.c(context);
                                      await cubit.removeFavourite(place.id);
                                      if (!context.mounted) return;
                                      if (cubit.state.toggle.isFailed) {
                                        AppSnackbars.error(
                                          cubit.state.toggle.errorMessage,
                                        );
                                      } else {
                                        AppSnackbars.info(
                                          'Removed ${place.name} from favourites',
                                        );
                                      }
                                    },
                                  ).withBottomAnimation();
                                },
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavouritesShimmer extends StatelessWidget {
  const _FavouritesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView.separated(
      padding: Space.h.t20 + Space.v.t12,
      itemCount: 3,
      separatorBuilder: (_, _) => Space.y.t12,
      itemBuilder: (_, _) => AppShimmer.rectangular(
        width: double.infinity,
        height: 112,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
