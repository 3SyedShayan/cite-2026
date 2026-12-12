part of 'leaderboard.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final ScrollController scrollController = ScrollController();
  late final LeaderboardCubit _leaderboardCubit;

  _ScreenState(BuildContext context) {
    _leaderboardCubit = LeaderboardCubit.c(context);
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_leaderboardCubit.attachLiveLeaderboard());
    });
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (maxScroll - currentScroll <= 200) {
      unawaited(_leaderboardCubit.loadMoreEntries());
    }
  }

  Future<void> onRefresh() async {
    await _leaderboardCubit.attachLiveLeaderboard();
    await _leaderboardCubit.refreshRankSummary();
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    unawaited(_leaderboardCubit.detachLiveLeaderboard());
    super.dispose();
  }
}
