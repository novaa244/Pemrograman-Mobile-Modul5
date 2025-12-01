import 'package:logger/logger.dart';
import '../models/location_model.dart';
import 'dart:convert';

class DataExportService {
  static final DataExportService _instance = DataExportService._internal();
  final logger = Logger();

  factory DataExportService() {
    return _instance;
  }

  DataExportService._internal();

  // Export measurement to JSON format
  String exportToJSON(LocationMeasurement measurement) {
    try {
      final json = jsonEncode(measurement.toJson());
      logger.i('Measurement exported to JSON');
      return json;
    } catch (e) {
      logger.e('Error exporting to JSON: $e');
      return '';
    }
  }

  // Export multiple measurements to JSON
  String exportMultipleToJSON(List<LocationMeasurement> measurements) {
    try {
      final json = jsonEncode(
        measurements.map((m) => m.toJson()).toList(),
      );
      logger.i('${measurements.length} measurements exported to JSON');
      return json;
    } catch (e) {
      logger.e('Error exporting multiple to JSON: $e');
      return '';
    }
  }

  // Import measurement from JSON
  LocationMeasurement? importFromJSON(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final measurement = LocationMeasurement.fromJson(json);
      logger.i('Measurement imported from JSON');
      return measurement;
    } catch (e) {
      logger.e('Error importing from JSON: $e');
      return null;
    }
  }

  // Generate CSV report
  String generateCSVReport(LocationMeasurement measurement) {
    try {
      final buffer = StringBuffer();

      // Header
      buffer.writeln('Location Measurement Report');
      buffer.writeln('Title,${measurement.title}');
      buffer.writeln('Mode,${measurement.mode}');
      buffer.writeln('Location Condition,${measurement.locationCondition}');
      buffer.writeln('Created,${measurement.createdAt}');
      buffer.writeln('Total Points,${measurement.measurements.length}');
      buffer.writeln('Average Accuracy,${measurement.averageAccuracy.toStringAsFixed(2)}m');
      buffer.writeln('Description,${measurement.description}');
      buffer.writeln('Notes,${measurement.notes}');
      buffer.writeln('');

      // Data
      buffer.writeln('No,Latitude,Longitude,Accuracy (m),Altitude (m),Speed (m/s),Timestamp,Address');
      for (int i = 0; i < measurement.measurements.length; i++) {
        final m = measurement.measurements[i];
        buffer.writeln(
          '${i + 1},'
          '${m.latitude},'
          '${m.longitude},'
          '${m.accuracy.toStringAsFixed(2)},'
          '${m.altitude.toStringAsFixed(2)},'
          '${m.speed.toStringAsFixed(2)},'
          '${m.timestamp},'
          '${m.address ?? 'N/A'}',
        );
      }

      logger.i('CSV report generated');
      return buffer.toString();
    } catch (e) {
      logger.e('Error generating CSV report: $e');
      return '';
    }
  }

  // Generate text report
  String generateTextReport(LocationMeasurement measurement) {
    try {
      final buffer = StringBuffer();

      buffer.writeln('═' * 80);
      buffer.writeln('LOCATION MEASUREMENT REPORT');
      buffer.writeln('═' * 80);
      buffer.writeln('');

      buffer.writeln('GENERAL INFORMATION');
      buffer.writeln('Title: ${measurement.title}');
      buffer.writeln('Mode: ${measurement.mode}');
      buffer.writeln('Location Condition: ${measurement.locationCondition}');
      buffer.writeln('Created: ${measurement.createdAt}');
      buffer.writeln('Total Data Points: ${measurement.measurements.length}');
      buffer.writeln('Average Accuracy: ${measurement.averageAccuracy.toStringAsFixed(2)}m');
      buffer.writeln('');

      buffer.writeln('SCENARIO DESCRIPTION');
      buffer.writeln(measurement.description);
      buffer.writeln('');

      buffer.writeln('ADDITIONAL NOTES');
      buffer.writeln(measurement.notes);
      buffer.writeln('');

      buffer.writeln('MEASUREMENT DATA');
      buffer.writeln('┌─────┬──────────────┬──────────────┬────────────┬────────────┬──────────────┬───────────────────────┬──────────────┐');
      buffer.writeln('│ No  │   Latitude   │  Longitude   │ Accuracy(m)│ Altitude(m)│  Speed(m/s)  │      Timestamp        │   Address    │');
      buffer.writeln('├─────┼──────────────┼──────────────┼────────────┼────────────┼──────────────┼───────────────────────┼──────────────┤');

      for (int i = 0; i < measurement.measurements.length; i++) {
        final m = measurement.measurements[i];
        buffer.writeln(
          '│${(i + 1).toString().padLeft(4)} │'
          '${m.latitude.toStringAsFixed(6).padLeft(12)} │'
          '${m.longitude.toStringAsFixed(6).padLeft(12)} │'
          '${m.accuracy.toStringAsFixed(2).padLeft(10)} │'
          '${m.altitude.toStringAsFixed(2).padLeft(10)} │'
          '${m.speed.toStringAsFixed(2).padLeft(12)} │'
          ' ${m.timestamp.padRight(19)} │'
          '${(m.address ?? 'N/A').substring(0, min(m.address?.length ?? 0, 12)).padRight(12)} │'
        );
      }

      buffer.writeln('└─────┴──────────────┴──────────────┴────────────┴────────────┴──────────────┴───────────────────────┴──────────────┘');
      buffer.writeln('');

      buffer.writeln('SUMMARY');
      buffer.writeln('• Maximum Accuracy: ${measurement.measurements.map((m) => m.accuracy).reduce((a, b) => a > b ? a : b).toStringAsFixed(2)}m');
      buffer.writeln('• Minimum Accuracy: ${measurement.measurements.map((m) => m.accuracy).reduce((a, b) => a < b ? a : b).toStringAsFixed(2)}m');
      buffer.writeln('• Average Accuracy: ${measurement.averageAccuracy.toStringAsFixed(2)}m');
      buffer.writeln('');

      buffer.writeln('═' * 80);
      buffer.writeln('END OF REPORT');
      buffer.writeln('═' * 80);

      logger.i('Text report generated');
      return buffer.toString();
    } catch (e) {
      logger.e('Error generating text report: $e');
      return '';
    }
  }
}

int min(int a, int b) => a < b ? a : b;
