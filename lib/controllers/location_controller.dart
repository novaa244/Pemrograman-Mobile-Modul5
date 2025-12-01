import 'package:get/get.dart';
import 'package:logger/logger.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import 'dart:async';

class LocationController extends GetxController {
  final locationService = LocationService();
  final logger = Logger();

  // Reactive variables
  final Rx<LocationData?> currentGpsLocation = Rx<LocationData?>(null);
  final Rx<LocationData?> currentNetworkLocation = Rx<LocationData?>(null);
  final RxList<LocationData> liveLocationHistory = RxList<LocationData>([]);

  final RxBool isLoading = RxBool(false);
  final RxBool isLiveLocationActive = RxBool(false);
  final RxString errorMessage = RxString('');

  // Measurement tracking
  final RxList<LocationMeasurement> measurements = RxList<LocationMeasurement>([]);
  final Rx<LocationData?> startingLocation = Rx<LocationData?>(null);

  StreamSubscription<LocationData>? _liveLocationSubscription;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  void _initializeController() async {
    bool hasPermission = await locationService.checkLocationPermission();
    if (!hasPermission) {
      await locationService.requestLocationPermissions();
    }
  }

  @override
  void onClose() {
    _liveLocationSubscription?.cancel();
    locationService.stopLiveLocationStream();
    super.onClose();
  }

  // ===========================
  // 🔵 GPS LOCATION
  // ===========================

  Future<void> getGPSLocation() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final location = await locationService.getGPSLocation();
      if (location != null) {
        currentGpsLocation.value = location;
        logger.i('GPS Location obtained: ${location.latitude}, ${location.longitude}');
      } else {
        errorMessage.value = 'Failed to get GPS location';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
      logger.e('Error getting GPS location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // 🔵 NETWORK LOCATION
  // ===========================

  Future<void> getNetworkLocation() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final location = await locationService.getNetworkLocation();
      if (location != null) {
        currentNetworkLocation.value = location;
        logger.i('Network Location obtained: ${location.latitude}, ${location.longitude}');
      } else {
        errorMessage.value = 'Failed to get network location';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
      logger.e('Error getting network location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // 🔵 LIVE LOCATION
  // ===========================

  void startLiveLocation() {
    try {
      if (isLiveLocationActive.value) {
        logger.w('Live location already active');
        return;
      }

      isLiveLocationActive.value = true;
      liveLocationHistory.clear();
      errorMessage.value = '';

      _liveLocationSubscription =
          locationService.getLiveLocationStream().listen(
        (LocationData location) {
          liveLocationHistory.add(location);

          // Calculate distance from starting point
          if (startingLocation.value != null) {
            double distance = locationService.calculateDistance(
              startingLocation.value!.latitude,
              startingLocation.value!.longitude,
              location.latitude,
              location.longitude,
            );
            location.distance = distance;
          }

          logger.i('Live location update: ${location.latitude}, ${location.longitude}');
        },
        onError: (error) {
          errorMessage.value = 'Error: $error';
          logger.e('Error in live location stream: $error');
          isLiveLocationActive.value = false;
        },
      );

      logger.i('Live location started');
    } catch (e) {
      errorMessage.value = 'Error: $e';
      logger.e('Error starting live location: $e');
      isLiveLocationActive.value = false;
    }
  }

  void stopLiveLocation() {
    _liveLocationSubscription?.cancel();
    _liveLocationSubscription = null;
    isLiveLocationActive.value = false;
    logger.i('Live location stopped');
  }

  // ===========================
  // 🔵 MEASUREMENT MANAGEMENT
  // ===========================

  void setStartingLocation(LocationData location) {
    startingLocation.value = location;
    logger.i('Starting location set: ${location.latitude}, ${location.longitude}');
  }

  Future<void> saveMeasurement({
    required String title,
    required String description,
    required String mode,
    required String locationCondition,
    required String notes,
  }) async {
    try {
      if (liveLocationHistory.isEmpty) {
        errorMessage.value = 'No measurements to save';
        return;
      }

      final measurement = LocationMeasurement(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        mode: mode,
        locationCondition: locationCondition,
        measurements: List.from(liveLocationHistory),
        createdAt: DateTime.now(),
        notes: notes,
      );

      measurements.add(measurement);
      logger.i('Measurement saved: ${measurement.id}');
    } catch (e) {
      errorMessage.value = 'Error saving measurement: $e';
      logger.e('Error saving measurement: $e');
    }
  }

  void clearMeasurements() {
    liveLocationHistory.clear();
    startingLocation.value = null;
    logger.i('Measurements cleared');
  }

  // ===========================
  // 🔵 DATA RETRIEVAL
  // ===========================

  List<LocationMeasurement> getMeasurements() {
    return measurements.toList();
  }

  LocationMeasurement? getMeasurementById(String id) {
    try {
      return measurements.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  void deleteMeasurement(String id) {
    measurements.removeWhere((m) => m.id == id);
    logger.i('Measurement deleted: $id');
  }
}
