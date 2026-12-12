import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beat_scroll/services/connectivity/connectivity_status.dart';

void main() {
  group('NetworkType Mapping', () {
    test('maps single ConnectivityResult correctly', () {
      expect(
        NetworkType.fromConnectivityResult(ConnectivityResult.wifi),
        NetworkType.wifi,
      );
      expect(
        NetworkType.fromConnectivityResult(ConnectivityResult.mobile),
        NetworkType.cellular,
      );
      expect(
        NetworkType.fromConnectivityResult(ConnectivityResult.none),
        NetworkType.none,
      );
      expect(
        NetworkType.fromConnectivityResult(ConnectivityResult.satellite),
        NetworkType.other,
      );
    });

    test('maps list of ConnectivityResults correctly', () {
      expect(
        NetworkType.fromConnectivityResults([ConnectivityResult.wifi]),
        NetworkType.wifi,
      );
      expect(
        NetworkType.fromConnectivityResults([
          ConnectivityResult.mobile,
          ConnectivityResult.wifi,
        ]),
        NetworkType.wifi,
      );
      expect(
        NetworkType.fromConnectivityResults([ConnectivityResult.none]),
        NetworkType.none,
      );
    });
  });

  group('ConnectivityStatus enum getters', () {
    test('boolean flags reflect enum state', () {
      expect(ConnectivityStatus.connected.isConnected, isTrue);
      expect(ConnectivityStatus.connected.isDisconnected, isFalse);
      expect(ConnectivityStatus.disconnected.isDisconnected, isTrue);
      expect(ConnectivityStatus.checking.isChecking, isTrue);
    });
  });
}
