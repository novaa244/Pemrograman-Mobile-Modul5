import 'package:flutter/material.dart';

class AnimationDemoPage extends StatefulWidget {
  const AnimationDemoPage({super.key});

  @override
  State<AnimationDemoPage> createState() => _AnimationDemoPageState();
}

class _AnimationDemoPageState extends State<AnimationDemoPage>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  late AnimationController controller;
  late Animation<double> rotateAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    rotateAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Eksperimen Animasi")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ============================
            // 1️⃣ Animasi Implisit
            // ============================
            const Text(
              "1. Animasi Implisit",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(seconds: 1),
              width: isExpanded ? 200 : 140,
              height: 70,
              decoration: BoxDecoration(
                color: isExpanded ? Colors.green : Colors.redAccent,
                borderRadius: BorderRadius.circular(isExpanded ? 30 : 8),
              ),
              alignment: Alignment.center,
              child: Text(
                isExpanded ? "Pesananmu diproses bro!" : "Butuh Sewa Camera?",
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),

            // ============================
            // 2️⃣ Animasi Eksplisit
            // ============================
            const Text(
              "2. Animasi Eksplisit",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            RotationTransition(
              turns: rotateAnimation,
              child: const Icon(Icons.refresh, size: 60, color: Colors.blue),
            ),
            const SizedBox(height: 40),

            // ============================
            // 3️⃣ Transisi Halaman (Hero)
            // ============================
            const Text(
              "3. Transisi Halaman (Hero)",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Hero(
              tag: 'cameraHero',
              child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                width: isExpanded ? 200 : 120,
                height: isExpanded ? 200 : 120,
                decoration: BoxDecoration(
                  color: isExpanded ? Colors.orange : Colors.blue,
                  borderRadius: BorderRadius.circular(isExpanded ? 100 : 16),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 50,
                ),
              ),
            ),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                setState(() => isExpanded = !isExpanded);
                controller.forward(from: 0);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 0, 0, 0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Jalankan Semua Animasi",
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
