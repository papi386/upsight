import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../models/processed_image.dart';

class GalleryPage extends StatelessWidget {
  final TreatmentType type;
  final String title;

  const GalleryPage({super.key, required this.type, required this.title});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<AppController>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadGallery(type);
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title,
            style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
      ),
      body: controller.galleryItems.isEmpty
          ? const Center(
              child:
                  Text('No items yet', style: TextStyle(color: Colors.white70)))
          : ListView.builder(
              itemCount: controller.galleryItems.length,
              itemBuilder: (context, index) {
                final item = controller.galleryItems[index];
                return Card(
                  color: Colors.grey[900],
                  margin: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Image.file(
                        File(item.imagePath),
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                      if (item.extractedText != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            item.extractedText!,
                            style: const TextStyle(color: Colors.white),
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
