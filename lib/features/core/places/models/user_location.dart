import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_location.freezed.dart';
part 'user_location.g.dart';

enum LocationStatus {
  initial,
  loading,
  ready,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  error,
}

@freezed
abstract class UserLocation with _$UserLocation {
  const UserLocation._();

  const factory UserLocation({
    required double lat,
    required double lng,
    required String label,
    String? subtitle,
    @Default(false) bool isPinnedToNust,
    double? actualLat,
    double? actualLng,
  }) = _UserLocation;

  factory UserLocation.fromJson(Map<String, dynamic> json) =>
      _$UserLocationFromJson(json);
}
