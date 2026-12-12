part of '../places.dart';

class _PlacesListener extends StatelessWidget {
  const _PlacesListener();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PlacesCubit, PlacesState>(
          listenWhen: (a, b) => a.fetch != b.fetch,
          listener: (_, state) {
            if (state.fetch.isFailed && state.places.isNotEmpty) {
              AppSnackbars.error(state.fetch.errorMessage);
            }
          },
        ),
        BlocListener<PlacesCubit, PlacesState>(
          listenWhen: (a, b) =>
              a.isRemoteSearching && !b.isRemoteSearching && !b.fetch.isFailed,
          listener: (_, state) {
            final query = state.lastRemoteSearchQuery;
            if (query != null && state.lastRemoteSearchResultCount == 0) {
              AppSnackbars.info('No study places found for "$query".');
            }
          },
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}
