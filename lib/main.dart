import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'pages/home_page.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/signup_page.dart';
import 'bindings/location_binding.dart';
import 'bindings/auth_binding.dart';

void main() {
  runApp(const RentalKameraApp());
}

class RentalKameraApp extends StatelessWidget {
  const RentalKameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CJ Kamera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xfff5f5f5),
      ),
      initialBinding: AuthBinding(),
      initialRoute: '/login',
      getPages: [
        GetPage(
          name: '/login',
          page: () => const LoginPage(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/signup',
          page: () => const SignupPage(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/home',
          page: () => const HomePage(),
          binding: LocationBinding(),
        ),
      ],
    );
  }
}
