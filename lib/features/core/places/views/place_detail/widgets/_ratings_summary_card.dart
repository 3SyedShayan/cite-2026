part of '../place_detail.dart';

class _RatingsSummaryCard extends StatelessWidget {
  final StudyPlace place;

  const _RatingsSummaryCard({required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<ReviewsCubit, ReviewsState>(
          builder: (context, reviewsState) {
            final detoxAvg = reviewsState.averageRatingFor(place.id);
            final detoxCount = reviewsState.reviewCountFor(place.id);
            final fetchState = reviewsState.fetchStateFor(place.id);
            final isCheckingReviews = fetchState.isLoading && detoxCount == 0;
            final userReview = reviewsState.userReviewFor(
              place.id,
              authState.user?.uid,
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Ratings',
                              style: AppText.h3b.cl(AppTheme.c.text),
                            ),
                            Space.y.t04,
                            Row(
                              children: [
                                Text(
                                  detoxAvg != null
                                      ? detoxAvg.toStringAsFixed(1)
                                      : '—',
                                  style: AppText.stat.cl(AppTheme.c.text),
                                ),
                                Space.x.t08,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    StarRatingBar(
                                      rating: detoxAvg ?? 0,
                                      size: 16,
                                    ),
                                    Space.y.t04,
                                    Text(
                                      detoxCount == 0
                                          ? 'No student reviews yet'
                                          : '$detoxCount ${detoxCount == 1 ? 'review' : 'reviews'} on Detox',
                                      style: AppText.l1.cl(AppTheme.c.subText),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (place.googleRating != null)
                        Container(
                          padding: Space.sym(SpaceToken.t12, SpaceToken.t08),
                          decoration: BoxDecoration(
                            color: AppTheme.c.subBackground,
                            borderRadius: 12.radius(),
                            border: Border.all(color: AppTheme.c.border),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Google',
                                style: AppText.l1.cl(AppTheme.c.subText),
                              ),
                              Space.y.t04,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppTheme.c.warning,
                                  ),
                                  Space.x.t04,
                                  Text(
                                    place.googleRating!.toStringAsFixed(1),
                                    style: AppText.b2b.cl(AppTheme.c.text),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  Space.y.t16,
                  AppButton(
                    label: isCheckingReviews
                        ? 'Loading Reviews...'
                        : (userReview != null
                            ? 'Edit Your Review'
                            : 'Write a Review'),
                    icon: userReview != null
                        ? Icons.edit_rounded
                        : Icons.rate_review_rounded,
                    style: .creamy,
                    size: .small,
                    state: isCheckingReviews ? .disabled : .def,
                    mainAxisSize: .max,
                    onTap: () => screenState.openReviewSheet(
                      context,
                      existingReview: userReview,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
