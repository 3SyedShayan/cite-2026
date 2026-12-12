part of 'place_detail.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final StudyPlace place;
  bool hoursExpanded = false;

  _ScreenState(BuildContext context, this.place) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final uid = AuthCubit.c(context).state.user?.uid;
      unawaited(ReviewsCubit.c(context).loadReviews(place.id, userId: uid));
    });
  }

  void toggleHours() {
    hoursExpanded = !hoursExpanded;
    notifyListeners();
  }

  Future<void> toggleFavourite(BuildContext context) async {
    final saved = await FavouritesCubit.c(context).toggleFavourite(place);
    if (!context.mounted) return;
    final favState = FavouritesCubit.c(context).state;
    if (favState.toggle.isFailed) {
      AppSnackbars.error(favState.toggle.errorMessage);
    } else {
      AppSnackbars.info(
        saved ? 'Saved ${place.name} to favourites' : 'Removed from favourites',
      );
    }
  }

  Future<void> openDirections() async {
    final uri = place.googleMapsUri != null && place.googleMapsUri!.isNotEmpty
        ? Uri.tryParse(place.googleMapsUri!)
        : Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${place.lat},${place.lng}',
          );
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      AppSnackbars.error('Could not open maps application.');
    }
  }

  Future<void> openWebsite() async {
    final raw = place.websiteUri;
    if (raw == null || raw.isEmpty) return;
    final uri = Uri.tryParse(raw);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      AppSnackbars.error('Could not open website.');
    }
  }

  Future<void> callPhone() async {
    final phone = place.phoneNumber;
    if (phone == null || phone.isEmpty) return;
    final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$sanitized');
    final launched = await launchUrl(uri);
    if (!launched) {
      AppSnackbars.error('Could not open dialer.');
    }
  }

  Future<void> openReviewSheet(
    BuildContext context, {
    PlaceReview? existingReview,
  }) async {
    final user = AuthCubit.c(context).state.user;
    if (user == null) {
      AppSnackbars.warning('Sign in to rate and review study places.');
      return;
    }

    final reviewsState = ReviewsCubit.c(context).state;
    final fetchState = reviewsState.fetchStateFor(place.id);
    final resolvedExisting =
        existingReview ?? reviewsState.userReviewFor(place.id, user.uid);
    if (resolvedExisting == null &&
        fetchState.isLoading &&
        reviewsState.reviewsFor(place.id).isEmpty) {
      return;
    }

    await showAppModalSheet<void>(
      context,
      builder: (_) => _ReviewFormSheet(
        place: place,
        existingReview: resolvedExisting,
        userId: user.uid,
        userName: user.displayName ?? 'Student',
        userPhotoUrl: user.photoUrl,
      ),
    );
  }

  Future<void> deleteUserReview(BuildContext context, PlaceReview review) async {
    final deleted = await ReviewsCubit.c(context).deleteReview(
      placeId: review.placeId,
      userId: review.userId,
    );
    if (!context.mounted) return;
    if (deleted) {
      AppSnackbars.info('Review deleted');
    }
  }
}
