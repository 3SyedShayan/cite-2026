part of '../places.dart';

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    return BlocBuilder<PlacesCubit, PlacesState>(
      buildWhen: (a, b) =>
          a.selectedCategory != b.selectedCategory ||
          a.searchQuery != b.searchQuery,
      builder: (context, state) {
        final hasText =
            screenState.searchController.text.isNotEmpty ||
            state.searchQuery.isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: Space.h.t20,
              child: TextField(
                controller: screenState.searchController,
                textInputAction: TextInputAction.search,
                style: AppText.b1.cl(AppTheme.c.text),
                onChanged: (v) => screenState.onSearchChanged(context, v),
                onSubmitted: (v) => screenState.onSearchSubmitted(context, v),
                decoration: InputDecoration(
                  hintText: 'Search libraries, study centres, cafés...',
                  hintStyle: AppText.b2.cl(AppTheme.c.hint),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppTheme.c.subText,
                  ),
                  suffixIcon: hasText
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.c.subText,
                          ),
                          onPressed: () => screenState.clearSearch(context),
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.c.specBackground,
                  contentPadding: Space.sym(SpaceToken.t16, SpaceToken.t12),
                  border: OutlineInputBorder(
                    borderRadius: 12.radius(),
                    borderSide: BorderSide(color: AppTheme.c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: 12.radius(),
                    borderSide: BorderSide(color: AppTheme.c.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: 12.radius(),
                    borderSide: BorderSide(
                      color: AppTheme.c.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            Space.y.t12,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: Space.h.t20,
              child: Row(
                children: [
                  AppChoiceChip(
                    label: const Text('All'),
                    selected: state.selectedCategory == null,
                    onSelected: (_) => PlacesCubit.c(context).setCategory(null),
                  ),
                  ...StudyPlaceCategory.values.map(
                    (cat) => Padding(
                      padding: Space.l.t08,
                      child: AppChoiceChip(
                        label: Text(cat.pluralLabel),
                        selected: state.selectedCategory == cat,
                        onSelected: (selected) => PlacesCubit.c(context)
                            .setCategory(selected ? cat : null),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
