part of '../places.dart';

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return BlocBuilder<PlacesCubit, PlacesState>(
      buildWhen: (a, b) => a.viewMode != b.viewMode,
      builder: (context, placesState) {
        return BlocBuilder<FavouritesCubit, FavouritesState>(
          buildWhen: (a, b) => a.items.length != b.items.length,
          builder: (context, favState) {
            final isMap = placesState.viewMode == PlacesViewMode.map;

            return AppPageHeader.tab(
              title: 'Study Places',
              subtitle: 'Libraries, study centres & cafés near campus',
              actions: [
                AppIconButton(
                  icon: favState.items.isNotEmpty
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: favState.items.isNotEmpty
                      ? AppTheme.c.error
                      : AppTheme.c.text,
                  showDot: favState.items.isNotEmpty,
                  tooltip: 'My Favourites (${favState.items.length})',
                  onTap: () => AppRoutes.favourites.push(context),
                ),
                AppIconButton(
                  icon: isMap
                      ? Icons.view_list_rounded
                      : Icons.map_rounded,
                  isActive: isMap,
                  tooltip: isMap ? 'List View' : 'Map View',
                  onTap: () => PlacesCubit.c(context).setViewMode(
                    isMap ? PlacesViewMode.list : PlacesViewMode.map,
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
