import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class RentFormPage extends StatefulWidget {
  const RentFormPage({super.key});

  @override
  State<RentFormPage> createState() => _RentFormPageState();
}

class _RentFormPageState extends State<RentFormPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final durationController = TextEditingController();
  final cameraTypeController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();

  File? selectedImage;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    ); // bisa juga .camera
    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Formulir Sewa Kamera"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nama Penyewa"),
                validator: (val) =>
                    val!.isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              TextFormField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Durasi (hari / jam)",
                ),
                validator: (val) =>
                    val!.isEmpty ? "Durasi tidak boleh kosong" : null,
              ),
              TextFormField(
                controller: cameraTypeController,
                decoration: const InputDecoration(labelText: "Tipe Kamera"),
                validator: (val) =>
                    val!.isEmpty ? "Tipe kamera tidak boleh kosong" : null,
              ),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Alamat Rumah Penyewa",
                ),
                validator: (val) =>
                    val!.isEmpty ? "Alamat rumah tidak boleh kosong" : null,
              ),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Nomor HP Penyewa",
                ),
                validator: (val) =>
                    val!.isEmpty ? "Nomor HP tidak boleh kosong" : null,
              ),
              const SizedBox(height: 20),

              // === Tombol Upload Foto Identitas ===
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.upload_file, color: Colors.white),
                    label: const Text(
                      "Upload KTP / KTM / Kartu Pelajar",
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (selectedImage != null)
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
              const SizedBox(height: 10),

              if (selectedImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    selectedImage!,
                    width: 150,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 30),

              // === Tombol Kirim ===
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 40,
                  ),
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    if (selectedImage == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Harap upload foto identitas terlebih dahulu!",
                          ),
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Sewa atas nama ${nameController.text} disimpan!",
                        ),
                      ),
                    );
                  }
                },
                child: const Text(
                  "Kirim",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
