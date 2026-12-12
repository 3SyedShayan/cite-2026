import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/shared/widgets/design/misc/app_badge.dart';

class CategoryBadge extends StatelessWidget {
  final StudyPlaceCategory category;
  final bool compact;

  const CategoryBadge({
    super.key,
    required this.category,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final (variant, icon) = switch (category) {
      StudyPlaceCategory.library => (
        AppBadgeVariant.primary,
        Icons.local_library_rounded,
      ),
      StudyPlaceCategory.studyCentre => (
        AppBadgeVariant.accent,
        Icons.menu_book_rounded,
      ),
      StudyPlaceCategory.cafe => (
        AppBadgeVariant.warning,
        Icons.local_cafe_rounded,
      ),
    };

    return AppBadge(
      label: compact ? category.shortLabel : category.label,
      variant: variant,
      icon: icon,
    );
  }
}
