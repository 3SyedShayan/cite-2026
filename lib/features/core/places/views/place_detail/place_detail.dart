import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/widgets/category_badge.dart';
import 'package:detox/features/core/places/widgets/star_rating_bar.dart';
import 'package:detox/features/core/reviews/models/place_review.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/buttons/app_back_button.dart';
import 'package:detox/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/avatar/safe_cached_avatar.dart';
import 'package:detox/shared/widgets/design/misc/app_badge.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/modals/app_modal_base.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';
import 'package:detox/shared/widgets/feedback/app_error_banner.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';
import 'package:detox/shared/widgets/forms/text_input/text_input.dart';

part '_state.dart';
part 'listeners/_review_listener.dart';
part 'static/_form_keys.dart';
part 'widgets/_hero_header.dart';
part 'widgets/_place_info_card.dart';
part 'widgets/_ratings_summary_card.dart';
part 'widgets/_review_form_sheet.dart';
part 'widgets/_reviews_section.dart';

class PlaceDetailScreen extends StatelessWidget {
  final StudyPlace place;

  const PlaceDetailScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (ctx) => _ScreenState(ctx, place),
      lazy: false,
      child: _Body(place: place),
    );
  }
}

class _Body extends StatelessWidget {
  final StudyPlace place;

  const _Body({required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      overlayBuilders: [_ReviewListener(placeId: place.id)],
      child: Container(
        decoration: BoxDecoration(gradient: AppTheme.c.screenGradient),
        child: RefreshIndicator(
          onRefresh: () => ReviewsCubit.c(context).loadReviews(
            place.id,
            userId: AuthCubit.c(context).state.user?.uid,
            forceRefresh: true,
          ),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _HeroHeader(place: place)),
              SliverPadding(
                padding: Space.h.t20 + Space.v.t16,
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _PlaceInfoCard(place: place),
                    Space.y.t16,
                    _RatingsSummaryCard(place: place),
                    Space.y.t16,
                    _ReviewsSection(place: place),
                    Space.y.t32,
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
