part of '../places.dart';

class _PlacesShimmer extends StatelessWidget {
  const _PlacesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView.separated(
      padding: Space.h.t20 + Space.v.t12,
      itemCount: 4,
      separatorBuilder: (_, _) => Space.y.t12,
      itemBuilder: (_, _) => AppShimmer.rectangular(
        width: double.infinity,
        height: 112,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
