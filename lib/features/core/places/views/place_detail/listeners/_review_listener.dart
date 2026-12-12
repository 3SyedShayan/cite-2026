part of '../place_detail.dart';

class _ReviewListener extends StatelessWidget {
  final String placeId;

  const _ReviewListener({required this.placeId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ReviewsCubit, ReviewsState>(
          listenWhen: (a, b) => a.submit != b.submit,
          listener: (_, state) {
            if (state.submit.isFailed) {
              AppSnackbars.error(state.submit.errorMessage);
            }
          },
        ),
        BlocListener<ReviewsCubit, ReviewsState>(
          listenWhen: (a, b) => a.delete != b.delete,
          listener: (_, state) {
            if (state.delete.isFailed) {
              AppSnackbars.error(state.delete.errorMessage);
            }
          },
        ),
        BlocListener<ReviewsCubit, ReviewsState>(
          listenWhen: (a, b) =>
              a.fetchStateFor(placeId) != b.fetchStateFor(placeId),
          listener: (_, state) {
            final fetchState = state.fetchStateFor(placeId);
            if (fetchState.isFailed && state.reviewsFor(placeId).isNotEmpty) {
              AppSnackbars.error(fetchState.errorMessage);
            }
          },
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}
