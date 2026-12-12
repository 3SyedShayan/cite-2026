part of '../place_detail.dart';

class _ReviewFormSheet extends StatefulWidget {
  final StudyPlace place;
  final PlaceReview? existingReview;
  final String userId;
  final String userName;
  final String? userPhotoUrl;

  const _ReviewFormSheet({
    required this.place,
    required this.existingReview,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
  });

  @override
  State<_ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<_ReviewFormSheet> {
  final _formKey = GlobalKey<FormBuilderState>();
  late int _rating;

  @override
  void initState() {
    super.initState();
    _rating = widget.existingReview?.rating ?? 5;
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;
    context.dismissKeyboard();

    final comment = (form.value[_FormKeys.comment] as String? ?? '').trim();
    final ok = await ReviewsCubit.c(context).submitReview(
      place: widget.place,
      userId: widget.userId,
      userName: widget.userName,
      userPhotoUrl: widget.userPhotoUrl,
      rating: _rating,
      comment: comment,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      AppSnackbars.success(
        widget.existingReview != null
            ? 'Review updated'
            : 'Thank you for sharing your review!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return BlocBuilder<ReviewsCubit, ReviewsState>(
      buildWhen: (a, b) => a.submit != b.submit,
      builder: (context, state) {
        final isSubmitting = state.submit.isLoading;

        return AppModalBase(
          icon: const Icon(Icons.rate_review_rounded),
          title: widget.existingReview != null
              ? 'Edit Review'
              : 'Rate & Review',
          subtitle: widget.place.name,
          scrollable: true,
          actions: [
            AppButton(
              label: isSubmitting
                  ? 'Saving...'
                  : (widget.existingReview != null
                      ? 'Update Review'
                      : 'Submit Review'),
              icon: Icons.check_rounded,
              style: .primary,
              size: .medium,
              state: isSubmitting ? .disabled : .def,
              mainAxisSize: .max,
              onTap: _submit,
            ),
            AppButton(
              label: 'Cancel',
              style: .creamy,
              size: .medium,
              state: isSubmitting ? .disabled : .def,
              mainAxisSize: .max,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
          child: FormBuilder(
            key: _formKey,
            initialValue: {
              _FormKeys.comment: widget.existingReview?.comment ?? '',
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.submit.isFailed)
                  AppErrorBanner(
                    message: state.submit.errorMessage,
                    onDismiss: () => ReviewsCubit.c(context).clearSubmitState(),
                  ),
                Text(
                  'Your Rating',
                  style: AppText.b2b.cl(AppTheme.c.text),
                ),
                Space.y.t08,
                Row(
                  children: [
                    StarRatingBar(
                      rating: _rating.toDouble(),
                      size: 30,
                      onRatingSelected: isSubmitting
                          ? null
                          : (value) => setState(() => _rating = value),
                    ),
                    Space.x.t08,
                    Text(
                      '$_rating / 5',
                      style: AppText.b2b.cl(AppTheme.c.subText),
                    ),
                  ],
                ),
                Space.y.t16,
                AppFormTextInput(
                  name: _FormKeys.comment,
                  heading: 'Study Spot Experience',
                  placeholder:
                      'Mention quietness, Wi-Fi speed, seating, or power outlets...',
                  maxLines: 4,
                  textCapitalization: .sentences,
                  textInputAction: .newline,
                  state: isSubmitting ? .disabled : .def,
                  validators: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) {
                      return 'Please share a short review.';
                    }
                    if (trimmed.length < ReviewsCubit.minCommentLength) {
                      return 'Review must be at least ${ReviewsCubit.minCommentLength} characters.';
                    }
                    if (trimmed.length > ReviewsCubit.maxCommentLength) {
                      return 'Review cannot exceed ${ReviewsCubit.maxCommentLength} characters.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
