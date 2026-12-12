part of 'cubit.dart';

enum PlacesViewMode { list, map }

@immutable
class PlacesState extends Equatable {
  final BlocState<List<StudyPlace>> fetch;
  final LocationStatus locationStatus;
  final String? locationErrorMessage;
  final UserLocation? userLocation;
  final List<StudyPlace> places;
  final StudyPlaceCategory? selectedCategory;
  final String searchQuery;
  final PlacesViewMode viewMode;
  final bool isShowingCachedData;
  final String? selectedMapPlaceId;

  const PlacesState({
    required this.fetch,
    required this.locationStatus,
    this.locationErrorMessage,
    this.userLocation,
    required this.places,
    this.selectedCategory,
    required this.searchQuery,
    required this.viewMode,
    required this.isShowingCachedData,
    this.selectedMapPlaceId,
  });

  PlacesState.def()
      : fetch = BlocState(),
        locationStatus = LocationStatus.initial,
        locationErrorMessage = null,
        userLocation = null,
        places = const [],
        selectedCategory = null,
        searchQuery = '',
        viewMode = PlacesViewMode.list,
        isShowingCachedData = false,
        selectedMapPlaceId = null;

  List<StudyPlace> get filteredPlaces {
    final q = searchQuery.trim().toLowerCase();
    return places.where((place) {
      if (selectedCategory != null && place.category != selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return place.name.toLowerCase().contains(q) ||
          place.address.toLowerCase().contains(q) ||
          place.category.label.toLowerCase().contains(q);
    }).toList();
  }

  StudyPlace? get selectedMapPlace {
    if (selectedMapPlaceId == null) return null;
    for (final p in filteredPlaces) {
      if (p.id == selectedMapPlaceId) return p;
    }
    return null;
  }

  PlacesState copyWith({
    BlocState<List<StudyPlace>>? fetch,
    LocationStatus? locationStatus,
    String? locationErrorMessage,
    bool clearLocationError = false,
    UserLocation? userLocation,
    bool clearUserLocation = false,
    List<StudyPlace>? places,
    StudyPlaceCategory? selectedCategory,
    bool clearSelectedCategory = false,
    String? searchQuery,
    PlacesViewMode? viewMode,
    bool? isShowingCachedData,
    String? selectedMapPlaceId,
    bool clearSelectedMapPlace = false,
  }) {
    return PlacesState(
      fetch: fetch ?? this.fetch,
      locationStatus: locationStatus ?? this.locationStatus,
      locationErrorMessage: clearLocationError
          ? null
          : (locationErrorMessage ?? this.locationErrorMessage),
      userLocation: clearUserLocation
          ? null
          : (userLocation ?? this.userLocation),
      places: places ?? this.places,
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      searchQuery: searchQuery ?? this.searchQuery,
      viewMode: viewMode ?? this.viewMode,
      isShowingCachedData: isShowingCachedData ?? this.isShowingCachedData,
      selectedMapPlaceId: clearSelectedMapPlace
          ? null
          : (selectedMapPlaceId ?? this.selectedMapPlaceId),
    );
  }

  @override
  List<Object?> get props => [
        fetch,
        locationStatus,
        locationErrorMessage,
        userLocation,
        places,
        selectedCategory,
        searchQuery,
        viewMode,
        isShowingCachedData,
        selectedMapPlaceId,
      ];
}
