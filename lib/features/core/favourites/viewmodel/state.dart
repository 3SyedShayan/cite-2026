part of 'cubit.dart';

@immutable
class FavouritesState extends Equatable {
  final BlocState<List<FavouritePlace>> fetch;
  final BlocState<void> toggle;
  final List<FavouritePlace> items;

  const FavouritesState({
    required this.fetch,
    required this.toggle,
    required this.items,
  });

  FavouritesState.def()
      : fetch = BlocState(),
        toggle = BlocState(),
        items = const [];

  Set<String> get savedIds => items.map((e) => e.placeId).toSet();

  bool isFavourite(String placeId) =>
      items.any((element) => element.placeId == placeId);

  FavouritesState copyWith({
    BlocState<List<FavouritePlace>>? fetch,
    BlocState<void>? toggle,
    List<FavouritePlace>? items,
  }) {
    return FavouritesState(
      fetch: fetch ?? this.fetch,
      toggle: toggle ?? this.toggle,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [fetch, toggle, items];
}
