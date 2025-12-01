import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:logger/logger.dart'; // Add logger package

class HttpTestPage extends StatelessWidget {
  const HttpTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HttpTestController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eksperimen HTTP & Async'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perbandingan HTTP vs Dio',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: controller.fetchWithHttp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: const Text('Jalankan Request via HTTP'),
                ),
                Text('HTTP Waktu: ${controller.httpTime} ms'),
                Text(controller.httpResult.value),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: controller.fetchWithDio,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                  ),
                  child: const Text('Jalankan Request via Dio'),
                ),
                Text('Dio Waktu: ${controller.dioTime} ms'),
                Text(controller.dioResult.value),

                const Divider(height: 30),

                const Text(
                  'Eksperimen Async (chained request)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    final result = await controller.chainedAsyncExample();
                    Get.snackbar(
                      'Hasil Async (async–await)',
                      result,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                  ),
                  child: const Text('Jalankan Chained Async (async–await)'),
                ),

                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    controller.callbackChainingExample((result) {
                      Get.snackbar(
                        'Hasil Async (callback)',
                        result,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                  ),
                  child: const Text(
                    'Jalankan Chained Async (callback chaining)',
                  ),
                ),

                const Divider(height: 30),
                const Text(
                  'Log Error:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(controller.errorLog.value),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class HttpTestController extends GetxController {
  var httpTime = 0.obs;
  var dioTime = 0.obs;
  var httpResult = ''.obs;
  var dioResult = ''.obs;
  var errorLog = ''.obs;

  // Add logger instance
  final Logger logger = Logger();

  // Function for HTTP request
  Future<void> fetchWithHttp() async {
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      stopwatch.stop();

      if (response.statusCode == 200) {
        httpResult.value = response.body;
        httpTime.value = stopwatch.elapsedMilliseconds;
        logger.i('HTTP request successful: ${response.body}'); // Log info
      } else {
        httpResult.value = 'Failed to load data';
        logger.e('HTTP request failed with status: ${response.statusCode}'); // Log error
      }
    } catch (e) {
      httpResult.value = 'Error: $e';
      logger.e('HTTP request error: $e'); // Log error
      errorLog.value = 'HTTP Error: $e';
    }
  }

  // Function for Dio request with detailed logging
  Future<void> fetchWithDio() async {
    final dio = Dio();

    // Adding interceptor for logging request and response details
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        logger.i("Request: ${options.method} ${options.uri}");
        logger.i("Request Headers: ${options.headers}");
        return handler.next(options); // continue with the request
      },
      onResponse: (response, handler) {
        logger.i("Response: ${response.statusCode} ${response.data}");
        logger.i("Response Headers: ${response.headers}");
        return handler.next(response); // continue with the response
      },
      onError: (DioError e, handler) {
        logger.e("Error: ${e.response?.statusCode} ${e.message}");
        if (e.response != null) {
          logger.e("Error Response Data: ${e.response?.data}");
        }
        return handler.next(e); // continue with the error
      },
    ));

    try {
      final stopwatch = Stopwatch()..start();
      final response = await dio.get('https://jsonplaceholder.typicode.com/posts');
      stopwatch.stop();

      if (response.statusCode == 200) {
        dioResult.value = response.data.toString();
        dioTime.value = stopwatch.elapsedMilliseconds;
        logger.i('Dio request successful: ${response.data}');
      } else {
        dioResult.value = 'Failed to load data';
        logger.e('Dio request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      dioResult.value = 'Error: $e';
      logger.e('Dio request error: $e');
      errorLog.value = 'Dio Error: $e';
    }
  }

  // Example of chained async (async/await)
  Future<String> chainedAsyncExample() async {
    try {
      final result1 = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      if (result1.statusCode == 200) {
        final result2 = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/comments'));
        return 'Async Result: ${result1.body} & ${result2.body}';
      } else {
        throw 'HTTP request failed';
      }
    } catch (e) {
      logger.e('Async chained error: $e');
      errorLog.value = 'Async Error: $e';
      return 'Error: $e';
    }
  }

  // Example of chained async (callback chaining)
  void callbackChainingExample(Function(String) callback) {
    http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts')).then((result1) {
      if (result1.statusCode == 200) {
        http.get(Uri.parse('https://jsonplaceholder.typicode.com/comments')).then((result2) {
          callback('Callback Result: ${result1.body} & ${result2.body}');
        }).catchError((e) {
          logger.e('Callback chaining error: $e');
          errorLog.value = 'Callback Error: $e';
          callback('Error: $e');
        });
      } else {
        logger.e('Callback request failed');
        errorLog.value = 'Callback Error: Failed to load posts';
        callback('Error: Failed to load posts');
      }
    }).catchError((e) {
      logger.e('Callback error: $e');
      errorLog.value = 'Callback Error: $e';
      callback('Error: $e');
    });
  }
}
