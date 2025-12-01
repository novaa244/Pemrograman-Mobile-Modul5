import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/location_controller.dart';
import '../../models/location_model.dart';
import '../../services/data_export_service.dart';

class ReportingPage extends StatelessWidget {
  final locationController = Get.find<LocationController>();

  ReportingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Measurement Report')),
      body: Obx(
        () {
          final measurements = locationController.measurements;

          if (measurements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.file_open,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No measurements yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start tracking to create measurements',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: measurements.length,
            itemBuilder: (context, index) {
              final measurement = measurements[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  onTap: () => _showMeasurementDetail(context, measurement),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    measurement.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    measurement.description,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getModeColor(measurement.mode),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                measurement.mode,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoItem(
                                Icons.data_saver_on,
                                '${measurement.measurements.length} Points',
                              ),
                            ),
                            Expanded(
                              child: _buildInfoItem(
                                Icons.precision_manufacturing,
                                '${measurement.averageAccuracy.toStringAsFixed(2)}m',
                              ),
                            ),
                            Expanded(
                              child: _buildInfoItem(
                                Icons.location_on,
                                measurement.locationCondition,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Created: ${DateFormat('dd MMM yyyy HH:mm').format(measurement.createdAt)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getModeColor(String mode) {
    switch (mode) {
      case 'GPS':
        return Colors.blue;
      case 'NETWORK':
        return Colors.orange;
      case 'LIVE':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildInfoItem(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showMeasurementDetail(
    BuildContext context,
    LocationMeasurement measurement,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    measurement.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),

              // Details
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailSection('General Information', [
                        ('Mode', measurement.mode),
                        ('Location Condition', measurement.locationCondition),
                        ('Total Points', measurement.measurements.length.toString()),
                        ('Average Accuracy', '${measurement.averageAccuracy.toStringAsFixed(2)}m'),
                        ('Created', DateFormat('dd MMM yyyy HH:mm').format(measurement.createdAt)),
                      ]),
                      const SizedBox(height: 16),
                      _buildDetailSection('Description', [
                        ('', measurement.description),
                      ]),
                      const SizedBox(height: 16),
                      _buildDetailSection('Notes', [
                        ('', measurement.notes),
                      ]),
                      const SizedBox(height: 16),
                      _buildDetailSection('Measurement Data', []),
                      const SizedBox(height: 12),
                      // Measurement table
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('No')),
                            DataColumn(label: Text('Lat')),
                            DataColumn(label: Text('Lon')),
                            DataColumn(label: Text('Acc (m)')),
                            DataColumn(label: Text('Timestamp')),
                          ],
                          rows: List.generate(
                            measurement.measurements.length,
                            (index) {
                              final m = measurement.measurements[index];
                              return DataRow(cells: [
                                DataCell(Text('${index + 1}')),
                                DataCell(Text(m.latitude.toStringAsFixed(6))),
                                DataCell(Text(m.longitude.toStringAsFixed(6))),
                                DataCell(Text(m.accuracy.toStringAsFixed(2))),
                                DataCell(Text(m.timestamp)),
                              ]);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _generateReport(measurement),
                      icon: const Icon(Icons.description),
                      label: const Text('View Report'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final exportService = DataExportService();
                        final report = exportService.generateTextReport(measurement);
                        _showReportDialog(report);
                      },
                      icon: const Icon(Icons.text_snippet),
                      label: const Text('Text Report'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        locationController.deleteMeasurement(measurement.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Measurement deleted')),
                        );
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<(String, String)> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: item.$1.isEmpty
                ? Text(
                    item.$2,
                    style: const TextStyle(fontSize: 12),
                  )
                : Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          item.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.$2,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  void _generateReport(LocationMeasurement measurement) {
    final exportService = DataExportService();
    final report = exportService.generateTextReport(measurement);
    _showReportDialog(report);
  }

  void _showReportDialog(String report) {
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: const Text('Generated Report'),
        content: SingleChildScrollView(
          child: Text(
            report,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 9),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
