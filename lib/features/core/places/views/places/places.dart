import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/models/user_location.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';
import 'package:detox/features/core/places/widgets/study_place_card.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/misc/app_badge.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';
import 'package:detox/shared/widgets/feedback/app_error_banner.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';
import 'package:detox/shared/widgets/forms/chips/app_choice_chip.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

part '_state.dart';
part 'listeners/_places_listener.dart';
part 'widgets/_api_error_view.dart';
part 'widgets/_header.dart';
part 'widgets/_location_banner.dart';
part 'widgets/_location_error_view.dart';
part 'widgets/_places_list.dart';
part 'widgets/_places_map.dart';
part 'widgets/_places_shimmer.dart';
part 'widgets/_search_and_filters.dart';

class PlacesScreen extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    List<StudyPlace> places,
    UserLocation userLocation,
  )? customMapBuilder;

  const PlacesScreen({super.key, this.customMapBuilder});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (ctx) => _ScreenState(ctx),
      lazy: false,
      child: _Body(customMapBuilder: customMapBuilder),
    );
  }
}

class _Body extends StatelessWidget {
  final Widget Function(
    BuildContext context,
    List<StudyPlace> places,
    UserLocation userLocation,
  )? customMapBuilder;

  const _Body({this.customMapBuilder});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      scaffoldBackgroundColor: Colors.transparent,
      keyboardHandler: true,
      overlayBuilders: const [_PlacesListener()],
      child: SafeArea(
        child: Column(
          children: [
            const _Header(),
            Expanded(
              child: BlocBuilder<PlacesCubit, PlacesState>(
                builder: (context, state) {
                  if (state.locationStatus == LocationStatus.initial ||
                      state.locationStatus == LocationStatus.loading) {
                    return AnimatedSwitcher(
                      duration: AppProps.medium,
                      child: const _PlacesShimmer(
                        key: ValueKey('places_loc_shimmer'),
                      ),
                    );
                  }

                  if (state.locationStatus != LocationStatus.ready ||
                      state.userLocation == null) {
                    return _LocationErrorView(state: state);
                  }

                  if (state.fetch.isLoading && state.places.isEmpty) {
                    return Column(
                      children: [
                        _LocationBanner(
                          location: state.userLocation!,
                          isCached: state.isShowingCachedData,
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: AppProps.medium,
                            child: const _PlacesShimmer(
                              key: ValueKey('places_fetch_shimmer'),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  if (state.fetch.isFailed && state.places.isEmpty) {
                    return Column(
                      children: [
                        _LocationBanner(
                          location: state.userLocation!,
                          isCached: false,
                        ),
                        Expanded(
                          child: _ApiErrorView(
                            message: state.fetch.errorMessage,
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _LocationBanner(
                        location: state.userLocation!,
                        isCached: state.isShowingCachedData,
                      ),
                      Space.y.t08,
                      const _SearchAndFilters(),
                      if (state.fetch.isLoading && state.places.isNotEmpty)
                        Padding(
                          padding: Space.t.t08,
                          child: LinearProgressIndicator(
                            minHeight: 2,
                            color: AppTheme.c.primary,
                            backgroundColor: AppTheme.c.primary.withValues(
                              alpha: 0.12,
                            ),
                          ),
                        ),
                      if (state.fetch.isFailed && state.places.isNotEmpty)
                        Padding(
                          padding: Space.h.t20 + Space.t.t08,
                          child: AppErrorBanner(
                            message: state.fetch.errorMessage,
                            onDismiss: () =>
                                PlacesCubit.c(context).dismissFetchError(),
                          ),
                        ),
                      Space.y.t08,
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: AppProps.medium,
                          child: state.viewMode == PlacesViewMode.map
                              ? _PlacesMap(
                                  key: const ValueKey('places_map_view'),
                                  places: state.filteredPlaces,
                                  userLocation: state.userLocation!,
                                  selectedPlace: state.selectedMapPlace,
                                  hasActiveFilter:
                                      state.selectedCategory != null ||
                                      state.searchQuery.trim().isNotEmpty,
                                  onClearFilters: () =>
                                      _ScreenState.s(context).clearAllFilters(
                                        context,
                                      ),
                                  onRefresh: () =>
                                      _ScreenState.s(context).onRefresh(context),
                                  customMapBuilder: customMapBuilder,
                                )
                              : _PlacesList(
                                  key: const ValueKey('places_list_view'),
                                  state: state,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
