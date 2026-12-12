part of '../places.dart';

class _LocationErrorView extends StatelessWidget {
  final PlacesState state;

  const _LocationErrorView({required this.state});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final cubit = PlacesCubit.c(context);

    final (icon, title, primaryLabel, primaryAction) =
        switch (state.locationStatus) {
      LocationStatus.serviceDisabled => (
        Icons.location_disabled_rounded,
        'GPS is turned off',
        'Open Location Settings',
        () async {
          final opened = await cubit.openLocationSettings();
          if (!opened) {
            AppSnackbars.error(
              'Could not open settings. Please enable location access in your device settings.',
            );
          }
        },
      ),
      LocationStatus.permissionDeniedForever => (
        Icons.settings_suggest_rounded,
        'Location permission blocked',
        'Open App Settings',
        () async {
          final opened = await cubit.openAppSettings();
          if (!opened) {
            AppSnackbars.error(
              'Could not open settings. Please enable location access in your device settings.',
            );
          }
        },
      ),
      LocationStatus.permissionDenied => (
        Icons.location_off_rounded,
        'Location access needed',
        'Grant Permission',
        () => cubit.loadNearbyPlaces(forceRefresh: true),
      ),
      _ => (
        Icons.gps_off_rounded,
        'Location unavailable',
        'Retry',
        () => cubit.loadNearbyPlaces(forceRefresh: true),
      ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: Space.h.t24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppEmptyState(
              icon: icon,
              title: title,
              subtitle: state.locationErrorMessage ??
                  'Allow location access so Detox can calculate distances to nearby study spots.',
              actionLabel: primaryLabel,
              actionIcon: Icons.my_location_rounded,
              actionStyle: AppButtonStyle.primary,
              onAction: () => primaryAction(),
              padding: Space.a.t12,
            ),
            Space.y.t08,
            AppButton(
              label: 'Explore around NUST University',
              icon: Icons.school_rounded,
              style: .creamy,
              size: .small,
              onTap: () => cubit.useNustFallbackLocation(),
            ),
            if (state.locationStatus == LocationStatus.serviceDisabled ||
                state.locationStatus == LocationStatus.permissionDeniedForever) ...[
              Space.y.t08,
              AppButton(
                label: 'Retry Location Check',
                icon: Icons.refresh_rounded,
                style: .creamy,
                size: .small,
                onTap: () => cubit.loadNearbyPlaces(forceRefresh: true),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
