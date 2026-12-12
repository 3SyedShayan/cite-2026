part of '../place_detail.dart';

class _ReviewListener extends StatelessWidget {
  const _ReviewListener();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReviewsCubit, ReviewsState>(
      listenWhen: (a, b) => a.submit != b.submit || a.delete != b.delete,
      listener: (_, state) {
        if (state.submit.isFailed) {
          AppSnackbars.error(state.submit.errorMessage);
        } else if (state.delete.isFailed) {
          AppSnackbars.error(state.delete.errorMessage);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
