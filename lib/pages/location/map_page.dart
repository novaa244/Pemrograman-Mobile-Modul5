import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../controllers/location_controller.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final locationController = Get.find<LocationController>();
  late MapController mapController;

  @override
  void initState() {
    super.initState();
    mapController = MapController();
  }

  @override
  void dispose() {
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location Map')),
      body: Stack(
        children: [
          Obx(
            () {
              final currentLocation = locationController.currentGpsLocation.value;
              final liveLocations = locationController.liveLocationHistory;
              final startingLocation = locationController.startingLocation.value;

              return FlutterMap(
                mapController: mapController,
                options: MapOptions(
                  center: currentLocation != null
                      ? LatLng(currentLocation.latitude, currentLocation.longitude)
                      : const LatLng(51.5, -0.09),
                  zoom: 17.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.demoo',
                  ),
                  MarkerLayer(
                    markers: [
                      if (currentLocation != null)
                        Marker(
                          point: LatLng(currentLocation.latitude, currentLocation.longitude),
                          builder: (ctx) => Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.location_on, color: Colors.white, size: 20),
                          ),
                        ),
                      for (int i = 0; i < liveLocations.length; i++)
                        Marker(
                          point: LatLng(liveLocations[i].latitude, liveLocations[i].longitude),
                          builder: (ctx) => Container(
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white, width: 1),
                            ),
                            child: Center(
                              child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      if (startingLocation != null)
                        Marker(
                          point: LatLng(startingLocation.latitude, startingLocation.longitude),
                          builder: (ctx) => Container(
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.flag, color: Colors.white, size: 20),
                          ),
                        ),
                    ],
                  ),
                  if (liveLocations.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: liveLocations.map((loc) => LatLng(loc.latitude, loc.longitude)).toList(),
                          color: Colors.green,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Obx(
              () {
                final currentLocation = locationController.currentGpsLocation.value;
                if (currentLocation == null) return const SizedBox.shrink();
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Current Location', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('${currentLocation.latitude.toStringAsFixed(6)}, ${currentLocation.longitude.toStringAsFixed(6)}', style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 4),
                        Text('Accuracy: ${currentLocation.accuracy.toStringAsFixed(2)}m', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: Obx(
              () {
                final count = locationController.liveLocationHistory.length;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(50)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(count.toString(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('points', style: TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  mini: true,
                  onPressed: () => mapController.move(mapController.center, mapController.zoom + 1),
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: () => mapController.move(mapController.center, mapController.zoom - 1),
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
