import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationService {
  Future<LocationPermission> checkPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException('Dịch vụ vị trí đang tắt. Hãy bật GPS hoặc tìm kiếm thủ công.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw LocationException('Bạn đã từ chối quyền vị trí. Hãy dùng tìm kiếm thủ công.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationException(
        'Quyền vị trí bị từ chối vĩnh viễn. Hãy mở Settings của thiết bị hoặc tìm kiếm thủ công.',
      );
    }

    return permission;
  }

  Future<Position> getCurrentLocation() async {
    await checkPermission();
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );
  }

  Future<String?> getCityName(double lat, double lon) async {
    final places = await placemarkFromCoordinates(lat, lon);
    if (places.isEmpty) {
      return null;
    }
    final place = places.first;
    return place.locality?.isNotEmpty == true
        ? place.locality
        : place.administrativeArea;
  }
}
