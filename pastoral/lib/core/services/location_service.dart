import 'dart:async';
import 'package:geolocator/geolocator.dart';

/// Singleton service for device GPS access.
/// Call [LocationService.instance.getCurrentPosition()] to get a one-shot fix.
/// Call [LocationService.instance.startStreaming()] to stream live updates.
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  Position? _lastPosition;
  Position? get lastPosition => _lastPosition;

  StreamSubscription<Position>? _subscription;

  /// Returns the current GPS position after requesting permission if needed.
  /// Returns null if permission is denied or GPS is unavailable.
  Future<Position?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _lastPosition = pos;
      return pos;
    } catch (_) {
      return null;
    }
  }

  /// Starts a continuous position stream.
  /// [onUpdate] is called with each new [Position].
  void startStreaming(void Function(Position) onUpdate) {
    _subscription?.cancel();
    _subscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 20, // metres before firing
          ),
        ).listen((pos) {
          _lastPosition = pos;
          onUpdate(pos);
        });
  }

  /// Stops the position stream.
  void stopStreaming() {
    _subscription?.cancel();
    _subscription = null;
  }
}
