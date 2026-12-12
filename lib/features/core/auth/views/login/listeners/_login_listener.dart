part of '../login.dart';

class _LoginListener extends StatelessWidget {
  const _LoginListener();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) =>
          prev.login.action != curr.login.action || prev.user != curr.user,
      listener: (context, state) async {
        if (state.login.isSuccess && state.user != null) {
          final uid = state.user!.uid;
          unawaited(FavouritesCubit.c(context).startObserving(uid));
          unawaited(FocusCubit.c(context).startObserving(uid));
          unawaited(RewardsCubit.c(context).startObserving(uid));
          await SettingsCubit.c(context).startObserving(uid);

          if (!context.mounted) return;
          unawaited(AppRoutes.home.pushAndClear(context));
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
