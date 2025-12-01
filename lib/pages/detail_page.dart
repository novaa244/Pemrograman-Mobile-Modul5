import 'package:flutter/material.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final kameraList = [
      {
        'nama': 'Canon EOS R6',
        'harga': 'Rp 250.000 / hari',
        'gambar': 'https://i.ibb.co.com/C5LPBYbS/canon-eos-r6.jpg',
      },
      {
        'nama': 'Sony A7 III',
        'harga': 'Rp 270.000 / hari',
        'gambar':
            'https://i.ibb.co.com/CpTf0PWZ/sony-ilce-7m3-alpha-a7-iii-mirrorless-1394217.jpg',
      },
      {
        'nama': 'GoPro Hero 10',
        'harga': 'Rp 150.000 / hari',
        'gambar': 'https://i.ibb.co.com/G4hqzRmt/go-pro-hero-10.jpg',
      },
      {
        'nama': 'EOS 1500D',
        'harga': 'Rp 170.000 / hari',
        'gambar': 'https://i.ibb.co.com/chxMDJc5/eos-1500-D.jpg',
      },
      {
        'nama': 'EOS 5D Mark IV',
        'harga': 'Rp 250.000 / hari',
        'gambar':
            'https://i.ibb.co.com/tw46J6sB/Canon-EOS5-DMark-IVBody-Only1.webp',
      },
      {
        'nama': 'EOS R100',
        'harga': 'Rp 270.000 / hari',
        'gambar':
            'https://i.ibb.co.com/qMGk8mHX/Kamera-Mirrorless-Canon-EOS-R100-Body-Only.jpg',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Kamera"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black, // teks & ikon jadi putih
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: kameraList.length,
        itemBuilder: (context, index) {
          final kamera = kameraList[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: Image.network(
                    kamera['gambar']!,
                    width: 120,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 50),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kamera['nama']!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          kamera['harga']!,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Kamu memilih ${kamera['nama']} untuk disewa!',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.shopping_cart, size: 18),
                            label: const Text('Sewa'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
