part of 'places.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final searchController = TextEditingController();
  Timer? _debounce;
  GoogleMapController? mapController;

  _ScreenState(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      unawaited(PlacesCubit.c(context).initializeIfNeeded());
    });
  }

  void onSearchChanged(BuildContext context, String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!context.mounted) return;
      PlacesCubit.c(context).setSearchQuery(value);
    });
  }

  void onSearchSubmitted(BuildContext context, String value) {
    _debounce?.cancel();
    context.dismissKeyboard();
    unawaited(PlacesCubit.c(context).searchRemote(value));
  }

  void clearSearch(BuildContext context) {
    _debounce?.cancel();
    searchController.clear();
    PlacesCubit.c(context).setSearchQuery('');
  }

  void clearAllFilters(BuildContext context) {
    _debounce?.cancel();
    searchController.clear();
    PlacesCubit.c(context).clearFilters();
  }

  Future<void> onRefresh(BuildContext context) async {
    await PlacesCubit.c(context).loadNearbyPlaces(forceRefresh: true);
  }

  Future<void> recenterOnNust(UserLocation location) async {
    final controller = mapController;
    if (controller == null) return;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(location.lat, location.lng),
            zoom: 14.5,
          ),
        ),
      );
    } catch (_) {}
  }

  Future<void> toggleFavourite(BuildContext context, StudyPlace place) async {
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

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    mapController?.dispose();
    super.dispose();
  }
}
