import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/shared/widgets/design/avatar/safe_cached_avatar.dart';

void main() {
  group('SafeCachedAvatar', () {
    testWidgets(
      'computes clamped maxWidth and maxHeight for CachedNetworkImageProvider',
      (tester) async {
        // Small radius (20 * 3 = 60, clamped to 120)
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SafeCachedAvatar(
                imageUrl: 'https://example.com/avatar1.jpg',
                radius: 20,
              ),
            ),
          ),
        );

        final smallAvatar = tester.widget<CircleAvatar>(
          find.byType(CircleAvatar),
        );
        expect(smallAvatar.backgroundImage, isA<CachedNetworkImageProvider>());
        final smallProvider =
            smallAvatar.backgroundImage! as CachedNetworkImageProvider;
        expect(smallProvider.maxWidth, 120);
        expect(smallProvider.maxHeight, 120);

        // Medium radius (60 * 3 = 180, within 120..300)
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SafeCachedAvatar(
                imageUrl: 'https://example.com/avatar2.jpg',
                radius: 60,
              ),
            ),
          ),
        );

        final midAvatar = tester.widget<CircleAvatar>(
          find.byType(CircleAvatar),
        );
        final midProvider =
            midAvatar.backgroundImage! as CachedNetworkImageProvider;
        expect(midProvider.maxWidth, 180);
        expect(midProvider.maxHeight, 180);

        // Large radius (120 * 3 = 360, clamped to 300)
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SafeCachedAvatar(
                imageUrl: 'https://example.com/avatar3.jpg',
                radius: 120,
              ),
            ),
          ),
        );

        final largeAvatar = tester.widget<CircleAvatar>(
          find.byType(CircleAvatar),
        );
        final largeProvider =
            largeAvatar.backgroundImage! as CachedNetworkImageProvider;
        expect(largeProvider.maxWidth, 300);
        expect(largeProvider.maxHeight, 300);
      },
    );

    testWidgets(
      'renders fallbackChild and null backgroundImage when url is invalid',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SafeCachedAvatar(
                imageUrl: 'https://docs.google.com/document/d/123',
                radius: 24,
                fallbackChild: Icon(Icons.person),
              ),
            ),
          ),
        );

        final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
        expect(avatar.backgroundImage, isNull);
        expect(find.byIcon(Icons.person), findsOneWidget);
      },
    );
  });
}
