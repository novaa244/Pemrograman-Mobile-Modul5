import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';
import '../models/location_model.dart';
import 'dart:async';
import 'package:intl/intl.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  final logger = Logger();

  factory LocationService() {
    return _instance;
  }

  LocationService._internal();

  StreamSubscription<Position>? _positionStream;

  // ===========================
  // 🔵 PERMISSIONS
  // ===========================

  Future<bool> requestLocationPermissions() async {
    try {
      final status = await Permission.location.request();
      logger.i('Location permission status: $status');
      return status.isGranted;
    } catch (e) {
      logger.e('Error requesting location permission: $e');
      return false;
    }
  }

  Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  Future<bool> requestBackgroundLocationPermission() async {
    try {
      final status = await Permission.location.request();
      if (status.isDenied) {
        await openAppSettings();
      }
      return status.isGranted;
    } catch (e) {
      logger.e('Error requesting background location permission: $e');
      return false;
    }
  }

  // ===========================
  // 🔵 GPS LOCATION
  // ===========================

  Future<LocationData?> getGPSLocation() async {
    try {
      bool hasPermission = await requestLocationPermissions();
      if (!hasPermission) {
        logger.w('GPS Location permission denied');
        return null;
      }

      bool isLocationServiceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        logger.w('Location service is disabled');
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 30),
      );

      // Get address
      String? address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        timestamp: DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(
          DateTime.fromMillisecondsSinceEpoch(
            position.timestamp.millisecondsSinceEpoch,
          ),
        ),
        locationType: 'GPS',
        address: address,
      );
    } catch (e) {
      logger.e('Error getting GPS location: $e');
      return null;
    }
  }

  // ===========================
  // 🔵 NETWORK LOCATION
  // ===========================

  Future<LocationData?> getNetworkLocation() async {
    try {
      bool hasPermission = await requestLocationPermissions();
      if (!hasPermission) {
        logger.w('Network Location permission denied');
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        timeLimit: const Duration(seconds: 15),
      );

      // Get address
      String? address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        timestamp: DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(
          DateTime.fromMillisecondsSinceEpoch(
            position.timestamp.millisecondsSinceEpoch,
          ),
        ),
        locationType: 'NETWORK',
        address: address,
      );
    } catch (e) {
      logger.e('Error getting network location: $e');
      return null;
    }
  }

  // ===========================
  // 🔵 LIVE LOCATION STREAM
  // ===========================

  Stream<LocationData> getLiveLocationStream({
    int distanceFilter = 10, // meters
    LocationAccuracy accuracy = LocationAccuracy.best,
  }) {
    return Geolocator.getPositionStream().asyncMap((position) async {
      String? address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      return LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        speed: position.speed,
        timestamp: DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(
          DateTime.fromMillisecondsSinceEpoch(
            position.timestamp.millisecondsSinceEpoch,
          ),
        ),
        locationType: 'LIVE',
        address: address,
      );
    });
  }

  void stopLiveLocationStream() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  // ===========================
  // 🔵 HELPER METHODS
  // ===========================

  Future<String?> _getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<geocoding.Placemark> placemarks =
          await geocoding.placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        return '${placemark.street}, ${placemark.locality}, ${placemark.postalCode}, ${placemark.country}';
      }
      return null;
    } catch (e) {
      logger.e('Error getting address: $e');
      return null;
    }
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      logger.e('Error getting last known position: $e');
      return null;
    }
  }
}
