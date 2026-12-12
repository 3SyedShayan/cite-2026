import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

class StarRatingBar extends StatelessWidget {
  final double rating;
  final double size;
  final ValueChanged<int>? onRatingSelected;
  final Color? activeColor;
  final Color? inactiveColor;

  const StarRatingBar({
    super.key,
    required this.rating,
    this.size = 16,
    this.onRatingSelected,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final filledColor = activeColor ?? AppTheme.c.warning;
    final emptyColor = inactiveColor ?? AppTheme.c.inkFaint;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<int>.generate(5, (i) => i + 1).map((starIndex) {
        final IconData icon;
        final Color color;
        if (rating >= starIndex) {
          icon = Icons.star_rounded;
          color = filledColor;
        } else if (rating >= starIndex - 0.5 && onRatingSelected == null) {
          icon = Icons.star_half_rounded;
          color = filledColor;
        } else {
          icon = Icons.star_outline_rounded;
          color = emptyColor;
        }

        final starWidget = Icon(icon, size: size, color: color);

        if (onRatingSelected == null) {
          return Padding(
            padding: Space.r.t04,
            child: starWidget,
          );
        }

        return AppTouch(
          onTap: () => onRatingSelected!(starIndex),
          child: Padding(
            padding: Space.sym(SpaceToken.t04, SpaceToken.t04),
            child: starWidget,
          ),
        );
      }).toList(),
    );
  }
}
