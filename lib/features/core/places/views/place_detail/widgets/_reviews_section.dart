part of '../place_detail.dart';

class _ReviewsSection extends StatelessWidget {
  final StudyPlace place;

  const _ReviewsSection({required this.place});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        return BlocBuilder<ReviewsCubit, ReviewsState>(
          builder: (context, state) {
            final fetchState = state.fetchStateFor(place.id);
            final reviews = state.reviewsFor(place.id);
            final uid = authState.user?.uid;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reviews',
                  style: AppText.h3b.cl(AppTheme.c.text),
                ),
                Space.y.t12,
                AnimatedSwitcher(
                  duration: AppProps.medium,
                  child: fetchState.isLoading && reviews.isEmpty
                      ? const _ReviewsShimmer(key: ValueKey('reviews_shimmer'))
                      : fetchState.isFailed && reviews.isEmpty
                      ? AppEmptyState(
                          key: const ValueKey('reviews_error'),
                          icon: Icons.cloud_off_rounded,
                          title: 'Could not load reviews',
                          subtitle: fetchState.errorMessage,
                          actionLabel: 'Retry',
                          actionIcon: Icons.refresh_rounded,
                          onAction: () => ReviewsCubit.c(context).loadReviews(
                            place.id,
                            userId: uid,
                            forceRefresh: true,
                          ),
                        )
                      : reviews.isEmpty
                      ? AppEmptyState(
                          key: const ValueKey('reviews_empty'),
                          icon: Icons.rate_review_outlined,
                          title: 'Be the first to review',
                          subtitle:
                              'Share noise level, Wi-Fi quality, or outlet availability with fellow students.',
                          actionLabel: 'Add Review',
                          actionIcon: Icons.add_comment_rounded,
                          onAction: () => screenState.openReviewSheet(context),
                        )
                      : Column(
                          key: const ValueKey('reviews_populated'),
                          children: reviews
                              .map(
                                (review) => Padding(
                                  padding: Space.b.t12,
                                  child: _ReviewTile(
                                    review: review,
                                    isOwner: uid != null && review.userId == uid,
                                    onEdit: () => screenState.openReviewSheet(
                                      context,
                                      existingReview: review,
                                    ),
                                    onDelete: () => screenState.deleteUserReview(
                                      context,
                                      review,
                                    ),
                                  ).withBottomAnimation(),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final PlaceReview review;
  final bool isOwner;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewTile({
    required this.review,
    required this.isOwner,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final dateText = DateFormat.yMMMd().format(review.updatedAt);

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: 16.radius(),
        border: Border.all(
          color: isOwner
              ? AppTheme.c.primary.withValues(alpha: 0.35)
              : AppTheme.c.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SafeCachedAvatar(
                imageUrl: review.userPhotoUrl ?? '',
                radius: 18,
                backgroundColor: AppTheme.c.primary.withValues(alpha: 0.12),
                fallbackChild: Text(
                  review.userName.isNotEmpty
                      ? review.userName[0].toUpperCase()
                      : 'S',
                  style: AppText.b2b.cl(AppTheme.c.primary),
                ),
              ),
              Space.x.t12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review.userName,
                            style: AppText.b1b.cl(AppTheme.c.text),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isOwner) ...[
                          Space.x.t08,
                          const AppBadge(
                            label: 'You',
                            variant: AppBadgeVariant.primary,
                          ),
                        ],
                      ],
                    ),
                    Space.y.t04,
                    Row(
                      children: [
                        StarRatingBar(
                          rating: review.rating.toDouble(),
                          size: 13,
                        ),
                        Space.x.t08,
                        Text(
                          dateText,
                          style: AppText.l1.cl(AppTheme.c.subText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isOwner) ...[
                AppIconButton(
                  icon: Icons.edit_outlined,
                  iconSize: 16,
                  padding: Space.a.t04,
                  tooltip: 'Edit review',
                  onTap: onEdit,
                ),
                Space.x.t04,
                AppIconButton(
                  icon: Icons.delete_outline_rounded,
                  iconSize: 16,
                  iconColor: AppTheme.c.error,
                  padding: Space.a.t04,
                  tooltip: 'Delete review',
                  onTap: onDelete,
                ),
              ],
            ],
          ),
          Space.y.t12,
          Text(
            review.comment,
            style: AppText.b1.cl(AppTheme.c.text),
          ),
        ],
      ),
    );
  }
}

class _ReviewsShimmer extends StatelessWidget {
  const _ReviewsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      children: [
        AppShimmer.rectangular(
          width: double.infinity,
          height: 100,
          borderRadius: BorderRadius.circular(16),
        ),
        Space.y.t12,
        AppShimmer.rectangular(
          width: double.infinity,
          height: 100,
          borderRadius: BorderRadius.circular(16),
        ),
      ],
    );
  }
}
