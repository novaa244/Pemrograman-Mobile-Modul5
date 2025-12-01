import 'package:flutter/material.dart';
import '../utils/app_drawer.dart';
import '../widgets/camera_card.dart';
import '../utils/animation_demo.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // 🔸 Menentukan jumlah kolom berdasarkan ukuran layar (3 breakpoint)
    final crossAxisCount = screenWidth >= 900
        ? 4 // desktop/web
        : screenWidth > 600
        ? 3 // tablet
        : 2; // smartphone

    final layanan = [
      {'icon': Icons.camera_alt, 'label': 'Kamera DSLR'},
      {'icon': Icons.videocam, 'label': 'Kamera Video'},
      {'icon': Icons.mic, 'label': 'Audio Set'},
      {'icon': Icons.lightbulb, 'label': 'Lighting'},
      {'icon': Icons.all_inclusive, 'label': 'Paket Komplit'},
    ];

    final status = [
      {'icon': Icons.hourglass_bottom, 'label': 'Menunggu', 'jumlah': 2},
      {'icon': Icons.local_shipping, 'label': 'Dikirim', 'jumlah': 1},
      {'icon': Icons.camera, 'label': 'Dalam Sewa', 'jumlah': 4},
      {'icon': Icons.check_circle, 'label': 'Selesai', 'jumlah': 10},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ============================
            // 🔹 INFO LAYANAN (MEDIAQUERY)
            // ============================
            const Text(
              "Info Layanan (MediaQuery)",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.2,
              children: List.generate(
                layanan.length,
                (index) => AnimatedCard(
                  delay: index * 150,
                  child: CameraCard(
                    icon: layanan[index]['icon'] as IconData,
                    label: layanan[index]['label'] as String,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ============================
            // 🔹 STATUS PENYEWAAN (LAYOUTBUILDER)
            // ============================
            const Text(
              "Status Penyewaan (LayoutBuilder)",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 900
                    ? 4
                    : constraints.maxWidth > 600
                    ? 3
                    : 2;

                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.4,
                  children: List.generate(
                    status.length,
                    (index) => AnimatedCard(
                      delay: 200 + (index * 150),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              status[index]['icon'] as IconData,
                              color: Colors.black,
                              size: 40,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              status[index]['label'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "${status[index]['jumlah']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AnimationDemoPage(),
                    ),
                  );
                },
                child: const Text("Lanjut ke Eksperimen Animasi"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// 🔸 Widget Animasi Reusable: Fade-in + Scale
// =======================================================
class AnimatedCard extends StatefulWidget {
  final Widget child;
  final int delay;

  const AnimatedCard({super.key, required this.child, this.delay = 0});

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _opacity = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _scale = Tween<double>(
      begin: 0.95,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
