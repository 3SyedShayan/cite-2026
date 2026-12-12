part of '../places.dart';

class _ApiErrorView extends StatelessWidget {
  final String message;

  const _ApiErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Center(
      child: SingleChildScrollView(
        padding: Space.h.t24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load study places',
              subtitle: message.isNotEmpty
                  ? message
                  : 'Check your internet connection and try again.',
              actionLabel: 'Retry',
              actionIcon: Icons.refresh_rounded,
              actionStyle: AppButtonStyle.primary,
              onAction: () =>
                  PlacesCubit.c(context).loadNearbyPlaces(forceRefresh: true),
              padding: Space.a.t12,
            ),
            Space.y.t08,
            AppButton(
              label: 'View My Favourites',
              icon: Icons.favorite_rounded,
              style: .creamy,
              size: .small,
              onTap: () => AppRoutes.favourites.push(context),
            ),
          ],
        ),
      ),
    );
  }
}
