import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/features/support/connectivity/viewmodel/notifier.dart';
import 'package:beat_scroll/features/support/connectivity/views/widgets/network_connectivity_overlay.dart';

class _FakeNetworkConnectivityNotifier extends NetworkConnectivityNotifier {
  _FakeNetworkConnectivityNotifier(this._initialState);

  final NetworkConnectivityState _initialState;

  @override
  NetworkConnectivityState build() => _initialState;

  @override
  void dismissFullPrompt() {
    state = state.copyWith(fullPromptDismissed: true);
  }

  @override
  Future<void> retryCheck() async {
    state = state.copyWith(isChecking: false);
  }
}

void main() {
  Widget wrap(NetworkConnectivityState initialState) {
    return ProviderScope(
      overrides: [
        networkConnectivityProvider.overrideWith(
          () => _FakeNetworkConnectivityNotifier(initialState),
        ),
      ],
      child: MaterialApp(
        theme: materialLightTheme,
        builder: (context, child) {
          App.init(context);
          return NetworkConnectivityOverlay(child: child);
        },
        home: const Scaffold(body: Center(child: Text('App Content'))),
      ),
    );
  }

  group('NetworkConnectivityOverlay', () {
    testWidgets('renders only child when connected', (tester) async {
      await tester.pumpWidget(
        wrap(
          const NetworkConnectivityState(
            reachability: ReachabilityState.connected,
            hasResolvedInitialCheck: true,
          ),
        ),
      );

      expect(find.text('App Content'), findsOneWidget);
      expect(find.text('No internet connection'), findsNothing);
      expect(
        find.text('You are offline. Connect to the internet to continue.'),
        findsNothing,
      );
    });

    testWidgets(
      'shows full offline prompt when offline and transitions to compact bar on Dismiss',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const NetworkConnectivityState(
              reachability: ReachabilityState.disconnected,
              hasResolvedInitialCheck: true,
            ),
          ),
        );

        expect(find.text('No internet connection'), findsOneWidget);
        expect(
          find.text(
            'Check your Wi‑Fi or mobile data, then try again. '
            'Beat Scroll needs a working connection.',
          ),
          findsOneWidget,
        );
        expect(find.text('Dismiss'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Dismiss'));
        await tester.pump();

        expect(find.text('No internet connection'), findsNothing);
        expect(
          find.text('You are offline. Connect to the internet to continue.'),
          findsOneWidget,
        );
      },
    );
  });
}
