part of 'places.dart';

class _ScreenState extends ChangeNotifier with WidgetsBindingObserver {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final searchController = TextEditingController();
  late final PlacesCubit _placesCubit;
  Timer? _debounce;
  GoogleMapController? mapController;

  _ScreenState(BuildContext context) {
    _placesCubit = PlacesCubit.c(context);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      unawaited(_placesCubit.initializeIfNeeded());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_placesCubit.recheckLocationIfBlocked());
    }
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
    await PlacesCubit.c(context).refreshCurrentLocationPlaces(forceRefresh: true);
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
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    searchController.dispose();
    mapController?.dispose();
    super.dispose();
  }
}
