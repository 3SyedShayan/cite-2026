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
  final bool isUsingFallbackLocation;
  final bool isRemoteSearching;
  final String? lastRemoteSearchQuery;
  final int? lastRemoteSearchResultCount;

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
    this.isUsingFallbackLocation = false,
    this.isRemoteSearching = false,
    this.lastRemoteSearchQuery,
    this.lastRemoteSearchResultCount,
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
        selectedMapPlaceId = null,
        isUsingFallbackLocation = false,
        isRemoteSearching = false,
        lastRemoteSearchQuery = null,
        lastRemoteSearchResultCount = null;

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
    bool? isUsingFallbackLocation,
    bool? isRemoteSearching,
    String? lastRemoteSearchQuery,
    int? lastRemoteSearchResultCount,
    bool clearLastRemoteSearch = false,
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
      isUsingFallbackLocation:
          isUsingFallbackLocation ?? this.isUsingFallbackLocation,
      isRemoteSearching: isRemoteSearching ?? this.isRemoteSearching,
      lastRemoteSearchQuery: clearLastRemoteSearch
          ? null
          : (lastRemoteSearchQuery ?? this.lastRemoteSearchQuery),
      lastRemoteSearchResultCount: clearLastRemoteSearch
          ? null
          : (lastRemoteSearchResultCount ?? this.lastRemoteSearchResultCount),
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
        isUsingFallbackLocation,
        isRemoteSearching,
        lastRemoteSearchQuery,
        lastRemoteSearchResultCount,
      ];
}
