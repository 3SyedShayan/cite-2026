import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/router/router.dart';
import 'package:beat_scroll/shared/widgets/feedback/app_snackbars.dart';

void main() {
  Widget buildTestApp({required Widget child}) {
    return ChangeNotifierProvider<SnackbarService>.value(
      value: SnackbarService.instance,
      child: MaterialApp(
        navigatorKey: navigator,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              App.init(context);
              return child;
            },
          ),
        ),
      ),
    );
  }

  group('SnackbarService & AppSnackbars Tests', () {
    testWidgets('shows success snackbar with title and message',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ElevatedButton(
            onPressed: () => AppSnackbars.success(
              'Operation completed',
              title: 'Great Success',
            ),
            child: const Text('Trigger Success'),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Success'));
      await tester.pump(); // Start animation
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Great Success'), findsOneWidget);
      expect(find.text('Operation completed'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('shows error snackbar with title and message',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ElevatedButton(
            onPressed: () => AppSnackbars.error(
              'Something failed',
              title: 'Failure',
            ),
            child: const Text('Trigger Error'),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Failure'), findsOneWidget);
      expect(find.text('Something failed'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('shows warning snackbar with title and message',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ElevatedButton(
            onPressed: () => AppSnackbars.warning(
              'Be careful',
              title: 'Caution',
            ),
            child: const Text('Trigger Warning'),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Warning'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Caution'), findsOneWidget);
      expect(find.text('Be careful'), findsOneWidget);
    });

    testWidgets('shows info snackbar with standardized signature',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: ElevatedButton(
            onPressed: () => AppSnackbars.info(
              'Information text',
              title: 'Notice',
            ),
            child: const Text('Trigger Info'),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Info'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Notice'), findsOneWidget);
      expect(find.text('Information text'), findsOneWidget);
    });

    testWidgets('triggers snackbar via context.snackbar Provider extension',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => context.snackbar.showSuccess('Via Provider'),
                child: const Text('Trigger Provider'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Trigger Provider'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Via Provider'), findsOneWidget);
    });

    testWidgets('hideCurrent dismisses visible snackbar immediately',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: Column(
            children: [
              ElevatedButton(
                onPressed: () => AppSnackbars.success('Visible Snackbar'),
                child: const Text('Show'),
              ),
              ElevatedButton(
                onPressed: () => AppSnackbars.hideCurrent(),
                child: const Text('Hide'),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Visible Snackbar'), findsOneWidget);

      await tester.tap(find.text('Hide'));
      await tester.pump(); // hide current
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Visible Snackbar'), findsNothing);
    });
  });
}

