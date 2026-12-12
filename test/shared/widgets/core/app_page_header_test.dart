import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/shared/widgets/core/buttons/app_back_button.dart';
import 'package:beat_scroll/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:beat_scroll/shared/widgets/core/header/app_page_header.dart';
import 'package:beat_scroll/shared/widgets/core/header/app_section_header.dart';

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

  group('AppPageHeader', () {
    testWidgets('tab variant renders h1b title, subtitle, and actions', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        wrap(
          AppPageHeader.tab(
            title: 'Internships',
            subtitle: 'Explore career & campus roles',
            actions: [
              AppIconButton(
                icon: Icons.search_rounded,
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      final titleText = tester.widget<Text>(find.text('Internships'));
      expect(titleText.style?.fontSize, 26);
      expect(titleText.style?.fontWeight, FontWeight.w700);
      expect(find.text('Explore career & campus roles'), findsOneWidget);
      expect(find.byType(AppBackButton), findsNothing);

      await tester.tap(find.byType(AppIconButton));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('page variant renders AppBackButton and h3b title', (
      tester,
    ) async {
      var backPressed = false;

      await tester.pumpWidget(
        wrap(
          AppPageHeader.page(
            title: 'Campus Events',
            subtitle: 'Discover upcoming gatherings & activities',
            onBack: () => backPressed = true,
          ),
        ),
      );

      final titleText = tester.widget<Text>(find.text('Campus Events'));
      expect(titleText.style?.fontSize, 16);
      expect(titleText.style?.fontWeight, FontWeight.w700);
      expect(find.byType(AppBackButton), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pump();
      expect(backPressed, isTrue);
    });

    testWidgets('searchField toggles smoothly with showSearch flag', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const AppPageHeader.tab(
            title: 'Events',
            showSearch: false,
            searchField: TextField(key: ValueKey('search_input')),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('search_input')), findsNothing);

      await tester.pumpWidget(
        wrap(
          const AppPageHeader.tab(
            title: 'Events',
            showSearch: true,
            searchField: TextField(key: ValueKey('search_input')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('search_input')), findsOneWidget);
    });
  });

  group('AppSectionHeader', () {
    testWidgets('renders primary and subtle styles and triggers action', (
      tester,
    ) async {
      var seeAllTapped = false;

      await tester.pumpWidget(
        wrap(
          Column(
            children: [
              AppSectionHeader(
                title: 'Communities',
                onActionTap: () => seeAllTapped = true,
              ),
              const AppSectionHeader(
                title: 'Preferences',
                style: AppSectionHeaderStyle.subtle,
              ),
            ],
          ),
        ),
      );

      final primary = tester.widget<Text>(find.text('Communities'));
      final subtle = tester.widget<Text>(find.text('Preferences'));

      expect(primary.style?.fontSize, 16);
      expect(subtle.style?.fontSize, 12);

      await tester.tap(find.text('See All'));
      await tester.pump();
      expect(seeAllTapped, isTrue);
    });
  });
}

