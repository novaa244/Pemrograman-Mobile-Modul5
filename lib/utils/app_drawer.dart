import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../pages/home_page.dart';
import '../pages/detail_page.dart';
import '../pages/rent_form_page.dart';
import '../pages/http_test_page.dart';
import '../pages/location/gps_location_page.dart';
import '../pages/location/network_location_page.dart';
import '../pages/location/live_location_page.dart';
import '../pages/location/map_page.dart';
import '../pages/reporting/reporting_page.dart';
import '../controllers/auth_controller.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  'https://i.ibb.co.com/jnbsygH/cj-camera.jpg',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black.withValues(alpha: 0.5),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.grey,
                        child: Icon(Icons.person, size: 30, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() {
                              final name = authController.currentUser.value?.name ?? 'User';
                              return Text(
                                "Halo, $name",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                            }),
                            Obx(() {
                              final email = authController.currentUser.value?.email ?? 'user@email.com';
                              return Text(
                                email,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.network_check),
            title: const Text("Eksperimen HTTP"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HttpTestPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera),
            title: const Text("Daftar Kamera"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DetailPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text("Formulir Sewa"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RentFormPage()),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'LOCATION FEATURES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text("GPS Location"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => GPSLocationPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text("Network Location"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NetworkLocationPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.navigation),
            title: const Text("Live Location"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LiveLocationPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text("Map View"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.assessment),
            title: const Text("Measurement Report"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ReportingPage()),
            ),
          ),
          const Divider(height: 30),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Apakah Anda yakin ingin logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () {
                        final authController = Get.find<AuthController>();
                        authController.logout();
                        Navigator.pop(context);
                      },
                      child: const Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
