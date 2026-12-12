part of 'points_history.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final ScrollController scrollController = ScrollController();
  late final RewardsCubit _rewardsCubit;

  _ScreenState(BuildContext context) {
    _rewardsCubit = RewardsCubit.c(context);
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_rewardsCubit.loadHistory(refresh: true));
    });
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (maxScroll - currentScroll <= 200) {
      unawaited(_rewardsCubit.loadMoreHistory());
    }
  }

  Future<void> onRefresh(BuildContext context) async {
    await _rewardsCubit.loadHistory(refresh: true);
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }
}
