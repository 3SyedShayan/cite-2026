part of 'cubit.dart';

@immutable
class ReviewsState extends Equatable {
  final Map<String, BlocState<List<PlaceReview>>> fetchByPlace;
  final Map<String, List<PlaceReview>> reviewsByPlace;
  final BlocState<PlaceReview> submit;
  final BlocState<void> delete;

  const ReviewsState({
    required this.fetchByPlace,
    required this.reviewsByPlace,
    required this.submit,
    required this.delete,
  });

  ReviewsState.def()
      : fetchByPlace = const {},
        reviewsByPlace = const {},
        submit = BlocState(),
        delete = BlocState();

  List<PlaceReview> reviewsFor(String placeId) =>
      reviewsByPlace[placeId] ?? const [];

  BlocState<List<PlaceReview>> fetchStateFor(String placeId) =>
      fetchByPlace[placeId] ?? BlocState();

  int reviewCountFor(String placeId) => reviewsFor(placeId).length;

  double? averageRatingFor(String placeId) {
    final list = reviewsFor(placeId);
    if (list.isEmpty) return null;
    final sum = list.fold<int>(0, (acc, item) => acc + item.rating);
    return sum / list.length;
  }

  PlaceReview? userReviewFor(String placeId, String? uid) {
    if (uid == null || uid.isEmpty) return null;
    for (final review in reviewsFor(placeId)) {
      if (review.userId == uid) return review;
    }
    return null;
  }

  ReviewsState copyWith({
    Map<String, BlocState<List<PlaceReview>>>? fetchByPlace,
    Map<String, List<PlaceReview>>? reviewsByPlace,
    BlocState<PlaceReview>? submit,
    BlocState<void>? delete,
  }) {
    return ReviewsState(
      fetchByPlace: fetchByPlace ?? this.fetchByPlace,
      reviewsByPlace: reviewsByPlace ?? this.reviewsByPlace,
      submit: submit ?? this.submit,
      delete: delete ?? this.delete,
    );
  }

  @override
  List<Object?> get props => [fetchByPlace, reviewsByPlace, submit, delete];
}
