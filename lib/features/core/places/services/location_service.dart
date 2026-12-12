import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/user_location.dart';
import 'package:detox/services/logging/app_log.dart';

class LocationResolutionResult {
  final LocationStatus status;
  final UserLocation? location;
  final String? message;

  const LocationResolutionResult({
    required this.status,
    this.location,
    this.message,
  });
}

/// Wraps `geolocator` permission & GPS checks and resolves campus coordinates.
class LocationService {
  LocationService._() : _isTest = false;

  static LocationService _instance = LocationService._();

  static LocationService get ins => _instance;

  @visibleForTesting
  static set ins(LocationService service) => _instance = service;

  @visibleForTesting
  LocationService.test() : _isTest = true;

  final bool _isTest;

  Future<LocationResolutionResult> resolveCurrentLocation() async {
    if (_isTest) {
      return LocationResolutionResult(
        status: LocationStatus.ready,
        location: fallbackNustLocation(),
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResolutionResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services (GPS) are turned off. Enable GPS to find study spots near you.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResolutionResult(
            status: LocationStatus.permissionDenied,
            message:
                'Location permission was denied. Allow location access to discover nearby study places.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResolutionResult(
          status: LocationStatus.permissionDeniedForever,
          message:
              'Location permission is permanently denied. Please enable it in app settings.',
        );
      }

      if (permission == LocationPermission.unableToDetermine) {
        return const LocationResolutionResult(
          status: LocationStatus.permissionDenied,
          message:
              'Location permission could not be determined. Allow location access to discover nearby study places.',
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } on TimeoutException {
        position = await _safeLastKnownPosition();
      } catch (e) {
        'Current GPS fetch fell back to last known position: $e'.appLog(
          tag: 'LOCATION',
          level: AppLogLevel.warning,
        );
        position = await _safeLastKnownPosition();
      }

      if (NustLocationConfig.pinToNustInCurrentBuild || position == null) {
        return LocationResolutionResult(
          status: LocationStatus.ready,
          location: UserLocation(
            lat: NustLocationConfig.latitude,
            lng: NustLocationConfig.longitude,
            label: NustLocationConfig.label,
            subtitle: NustLocationConfig.subtitle,
            isPinnedToNust: true,
            actualLat: position?.latitude,
            actualLng: position?.longitude,
          ),
        );
      }

      return LocationResolutionResult(
        status: LocationStatus.ready,
        location: UserLocation(
          lat: position.latitude,
          lng: position.longitude,
          label: 'Current Location',
          subtitle:
              '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
          isPinnedToNust: false,
          actualLat: position.latitude,
          actualLng: position.longitude,
        ),
      );
    } catch (e, s) {
      'Failed to resolve location: $e\n$s'.appLog(
        tag: 'LOCATION',
        level: AppLogLevel.error,
      );
      return const LocationResolutionResult(
        status: LocationStatus.error,
        message: 'Could not determine your GPS location. Please try again.',
      );
    }
  }

  UserLocation fallbackNustLocation() {
    return const UserLocation(
      lat: NustLocationConfig.latitude,
      lng: NustLocationConfig.longitude,
      label: NustLocationConfig.label,
      subtitle: NustLocationConfig.subtitle,
      isPinnedToNust: true,
    );
  }

  Future<Position?> _safeLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      'Last known GPS fetch failed; falling back to campus anchor: $e'.appLog(
        tag: 'LOCATION',
        level: AppLogLevel.warning,
      );
      return null;
    }
  }

  Future<bool> openLocationSettings() async {
    if (_isTest) return true;
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  Future<bool> openAppSettings() async {
    if (_isTest) return true;
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
