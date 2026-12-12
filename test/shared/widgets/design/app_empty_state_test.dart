import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/shared/widgets/core/buttons/button.dart';
import 'package:beat_scroll/shared/widgets/design/misc/app_empty_state.dart';
import 'package:beat_scroll/shared/widgets/forms/chips/app_choice_chip.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? materialLightTheme,
      builder: (context, inner) {
        App.init(context);
        return inner!;
      },
      home: Scaffold(body: child),
    );
  }

  group('AppEmptyState', () {
    testWidgets('renders icon, title, subtitle, and optional CTA', (
      tester,
    ) async {
      var actionPressed = false;

      await tester.pumpWidget(
        wrap(
          AppEmptyState(
            icon: Icons.work_off_outlined,
            title: 'No internships posted yet',
            subtitle: 'Check back soon for new listings.',
            actionLabel: 'Clear Filters',
            onAction: () => actionPressed = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byIcon(Icons.work_off_outlined), findsOneWidget);
      expect(find.text('No internships posted yet'), findsOneWidget);
      expect(find.text('Check back soon for new listings.'), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(seconds: 2));
      expect(actionPressed, isTrue);
    });

    testWidgets('omits CTA button when actionLabel is null', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AppEmptyState(
            icon: Icons.notifications_none_rounded,
            title: 'No notifications yet',
            subtitle: 'You are all caught up.',
          ),
        ),
      );

      expect(find.byType(AppButton), findsNothing);
    });
  });

  group('AppChoiceChip', () {
    testWidgets('toggles selection without relying on Theme.of', (
      tester,
    ) async {
      bool? nextValue;

      await tester.pumpWidget(
        wrap(
          AppChoiceChip(
            label: const Text('Remote'),
            selected: false,
            onSelected: (val) => nextValue = val,
          ),
          theme: materialDarkTheme,
        ),
      );

      expect(find.text('Remote'), findsOneWidget);
      await tester.tap(find.text('Remote'));
      await tester.pump();
      expect(nextValue, isTrue);
    });
  });
}
