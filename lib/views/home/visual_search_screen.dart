import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:upsight/controllers/visual_search_controller.dart';
import 'package:upsight/services/image_crop_service.dart';
import 'image_crop_screen.dart';

class VisualSearchScreen extends StatelessWidget {
  const VisualSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VisualSearchController(),
      // ✅ Use builder to get a context that includes the provider
      child: const _VisualSearchBody(),
    );
  }
}

// ✅ Separate widget that has access to the provider
class _VisualSearchBody extends StatelessWidget {
  const _VisualSearchBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('UPSIGHT SEARCH',
            style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder, color: Colors.cyan),
            onPressed: () async {
              final picker = ImagePicker();
              final picked = await picker.pickImage(source: ImageSource.gallery);
              if (picked == null) return;

              final image = File(picked.path);

              if (!context.mounted) return;

              final rect = await Navigator.push<Rect>(
                context,
                MaterialPageRoute(
                  builder: (_) => ImageCropScreen(image: image),
                ),
              );

              if (rect == null) return;

              final cropped = await ImageCropService().crop(image, rect);

              if (!context.mounted) return;

              // ✅ Now this context has access to the provider
              await context.read<VisualSearchController>().search(context, cropped);
            },
          )
        ],
      ),
      body: Consumer<VisualSearchController>(
        builder: (context, controller, _) {
          if (controller.loading) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.cyan));
          }
          if (controller.lensUrl != null) {
            return Center(
              child: ElevatedButton(
                onPressed: () => launchUrl(Uri.parse(controller.lensUrl!)),
                child: const Text('OPEN GOOGLE LENS'),
              ),
            );
          }
          return const Center(
            child: Text(
              'Select an object to search',
              style: TextStyle(color: Colors.white70),
            ),
          );
        },
      ),
    );
  }
}