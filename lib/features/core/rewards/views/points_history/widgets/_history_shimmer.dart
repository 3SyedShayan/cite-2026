part of '../points_history.dart';

class _HistoryShimmer extends StatelessWidget {
  const _HistoryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView.separated(
      padding: Space.h.t20 + Space.v.t12,
      itemCount: 6,
      separatorBuilder: (_, _) => Space.y.t12,
      itemBuilder: (_, _) => AppShimmer.rectangular(
        width: double.infinity,
        height: 78,
        borderRadius: BorderRadius.circular(AppProps.radiusXl),
      ),
    );
  }
}
