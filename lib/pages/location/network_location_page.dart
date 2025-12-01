import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/location_controller.dart';
import '../../models/location_model.dart';

class NetworkLocationPage extends StatelessWidget {
  final locationController = Get.find<LocationController>();

  NetworkLocationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Network Location Test')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Network Location Detection',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Get location using cellular and WiFi networks (lower accuracy, faster).',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Get Location Button
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: locationController.isLoading.value
                      ? null
                      : () => locationController.getNetworkLocation(),
                  icon: locationController.isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.location_on),
                  label: Text(locationController.isLoading.value
                      ? 'Getting Location...'
                      : 'Get Network Location'),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Error Message
            Obx(
              () => locationController.errorMessage.value.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        locationController.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),

            // Location Data
            Obx(
              () {
                final location = locationController.currentNetworkLocation.value;
                if (location == null) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No location data yet.\nTap "Get Network Location" to start.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                return _buildLocationDataCard(location);
              },
            ),
            const SizedBox(height: 16),

            // Comparison Info
            Obx(
              () {
                final networkLoc = locationController.currentNetworkLocation.value;
                final gpsLoc = locationController.currentGpsLocation.value;

                if (networkLoc != null && gpsLoc != null) {
                  final distance = locationController.locationService
                      .calculateDistance(
                        networkLoc.latitude,
                        networkLoc.longitude,
                        gpsLoc.latitude,
                        gpsLoc.longitude,
                      );
                  return Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Comparison with GPS',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Network Accuracy',
                                      style: TextStyle(fontSize: 12)),
                                  Text(
                                    '${networkLoc.accuracy.toStringAsFixed(2)} m',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('GPS Accuracy',
                                      style: TextStyle(fontSize: 12)),
                                  Text(
                                    '${gpsLoc.accuracy.toStringAsFixed(2)} m',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Distance',
                                      style: TextStyle(fontSize: 12)),
                                  Text(
                                    '${distance.toStringAsFixed(2)} m',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationDataCard(LocationData location) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Location Data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildDataRow('Latitude', location.latitude.toString()),
            _buildDataRow('Longitude', location.longitude.toString()),
            _buildDataRow('Accuracy', '${location.accuracy.toStringAsFixed(2)} m'),
            _buildDataRow('Altitude', '${location.altitude.toStringAsFixed(2)} m'),
            _buildDataRow('Speed', '${location.speed.toStringAsFixed(2)} m/s'),
            _buildDataRow('Timestamp', location.timestamp),
            if (location.address != null)
              _buildDataRow('Address', location.address!),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
