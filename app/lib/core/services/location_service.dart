import 'package:geolocator/geolocator.dart';

/// إحداثيات مقروءة من الجهاز بموافقة المستخدم.
class DevicePosition {
  const DevicePosition({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationFailure implements Exception {
  const LocationFailure({this.kind});

  /// denied أو disabled أو unavailable.
  final String? kind;
}

/// قراءة الموقع الحالي. تُستبدل في الاختبارات ببديل لا يفتح نظام الجهاز.
abstract class LocationService {
  Future<DevicePosition?> currentPosition();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<DevicePosition?> currentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) throw const LocationFailure(kind: 'disabled');

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationFailure(kind: 'denied');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return DevicePosition(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
