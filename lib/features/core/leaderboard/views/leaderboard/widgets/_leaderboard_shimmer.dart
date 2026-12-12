part of '../leaderboard.dart';

class _LeaderboardShimmer extends StatelessWidget {
  const _LeaderboardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView(
      padding: Space.h.t20 + Space.v.t12,
      children: [
        AppShimmer.rectangular(
          width: double.infinity,
          height: 156,
          borderRadius: BorderRadius.circular(AppProps.radiusXl),
        ),
        Space.y.t16,
        for (var i = 0; i < 6; i++) ...[
          if (i > 0) Space.y.t12,
          AppShimmer.rectangular(
            width: double.infinity,
            height: 68,
            borderRadius: BorderRadius.circular(AppProps.radiusXl),
          ),
        ],
      ],
    );
  }
}
