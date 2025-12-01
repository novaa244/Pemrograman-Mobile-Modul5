import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HttpTestController extends GetxController {
  // =============================
  // 🔹 Observables
  // =============================
  var httpTime = 0.obs;
  var dioTime = 0.obs;
  var httpResult = ''.obs;
  var dioResult = ''.obs;
  var errorLog = ''.obs;

  // Ganti endpoint sesuai kebutuhan (misalnya API publik)
  final url = 'https://restcountries.com/v3.1/all';

  // =============================
  // 🔹 Eksperimen HTTP Package
  // =============================
  Future<void> fetchWithHttp() async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await http.get(Uri.parse(url));
      stopwatch.stop();
      httpTime.value = stopwatch.elapsedMilliseconds;

      if (response.statusCode == 200) { //penanganan error http
        final data = jsonDecode(response.body);
        httpResult.value = 'Data: ${data.length} negara';
        errorLog.value = '';
      } else {
        errorLog.value = 'HTTP Error: ${response.statusCode}';
      }
    } catch (e) {
      stopwatch.stop();
      errorLog.value = 'HTTP Exception: $e';
    }
  }

  // =============================
  // 🔹 Eksperimen Dio Package
  // =============================
  Future<void> fetchWithDio() async {
    final dio = Dio(
      BaseOptions(
        validateStatus: (status) => true, // agar tetap memproses status 400-499
      ),
    );

    final stopwatch = Stopwatch()..start();
    try { // penanganan dengan dio
      final response = await dio.get(url);
      stopwatch.stop();
      dioTime.value = stopwatch.elapsedMilliseconds;

      if (response.statusCode == 200) {
        dioResult.value = 'Data: ${(response.data as List).length} negara';
        errorLog.value = '';
      } else {
        errorLog.value =
            'Dio Error: ${response.statusCode} - ${response.statusMessage}';
      }
    } catch (e) {
      stopwatch.stop();
      errorLog.value = 'Dio Exception: $e';
    }
  }

  // =============================
  // 🔹 Eksperimen Async Handling
  // =============================
  Future<String> chainedAsyncExample() async {
    try {
      print('Mulai chained async...');
      final weather = await fetchWeather();
      print('Weather: $weather');
      final recommendation = await recommendClothing(weather);
      print('Recommendation: $recommendation');
      return recommendation;
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<String> fetchWeather() async {
    await Future.delayed(const Duration(seconds: 1));
    return 'Cerah'; // simulasi data API
  }

  Future<String> recommendClothing(String weather) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (weather == 'Cerah') {
      return 'Gunakan pakaian ringan dan kacamata hitam 😎';
    } else {
      return 'Bawa payung dan kenakan jaket!';
    }
  }

  // =============================
  // 🔹 Versi Callback Chaining (tanpa async-await)
  // =============================
  void callbackChainingExample(Function(String) onDone) {
    fetchWeather()
        .then((weather) {
          recommendClothing(weather)
              .then((recommendation) {
                onDone(recommendation);
              })
              .catchError((e) {
                onDone('Error: $e');
              });
        })
        .catchError((e) {
          onDone('Error: $e');
        });
  }
}