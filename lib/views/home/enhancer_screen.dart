import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/image_enhancement_controller.dart';
import '../../controllers/app_controller.dart'; // ✅ ADD THIS

class EnhancerScreen extends StatelessWidget {
  const EnhancerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ImageEnhancementController(),
      child: const _EnhancerBody(),
    );
  }
}

class _EnhancerBody extends StatelessWidget {
  const _EnhancerBody();

  Future<void> _pickAndEnhance(BuildContext context,
      {String mode = 'normal'}) async {
    // ✅ Get userId from AppController
    final appController = Provider.of<AppController>(context, listen: false);
    final userId = appController.user?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    final file = File(picked.path);

    if (!context.mounted) return;

    // ✅ Pass userId as the third argument
    await context.read<ImageEnhancementController>().enhanceImage(
          context,
          file,
          userId, // ✅ ADD THIS
          mode: mode,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'ENHANCE IMAGE',
          style: TextStyle(color: Colors.cyan, fontFamily: 'Retro'),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.auto_fix_high, color: Colors.cyan),
            onSelected: (value) {
              _pickAndEnhance(context, mode: value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'simple',
                child: Row(
                  children: [
                    Icon(Icons.speed),
                    SizedBox(width: 8),
                    Text('Simple Enhancement'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'normal',
                child: Row(
                  children: [
                    Icon(Icons.auto_fix_normal),
                    SizedBox(width: 8),
                    Text('Normal Enhancement'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'aggressive',
                child: Row(
                  children: [
                    Icon(Icons.auto_fix_high),
                    SizedBox(width: 8),
                    Text('Aggressive Enhancement'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ImageEnhancementController>(
        builder: (context, controller, _) {
          if (controller.isProcessing) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyan),
                  SizedBox(height: 20),
                  Text(
                    'Enhancing with OpenCV...',
                    style: TextStyle(color: Colors.cyan, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          if (controller.enhanced != null && controller.original != null) {
            return Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Original
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8.0),
                              color: Colors.grey[900],
                              child: const Text(
                                'ORIGINAL',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Retro',
                                ),
                              ),
                            ),
                            Expanded(
                              child: InteractiveViewer(
                                child: Image.file(
                                  controller.original!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Divider
                      Container(
                        width: 2,
                        color: Colors.cyan,
                      ),
                      // Enhanced
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8.0),
                              color: Colors.cyan.withOpacity(0.2),
                              child: const Text(
                                'ENHANCED',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.cyan,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Retro',
                                ),
                              ),
                            ),
                            Expanded(
                              child: InteractiveViewer(
                                child: Image.file(
                                  controller.enhanced!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Action buttons
                Container(
                  color: Colors.grey[900],
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _pickAndEnhance(context, mode: 'simple'),
                              icon: const Icon(Icons.speed, size: 18),
                              label: const Text('SIMPLE'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700],
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _pickAndEnhance(context, mode: 'normal'),
                              icon: const Icon(Icons.auto_fix_normal, size: 18),
                              label: const Text('NORMAL'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.cyan[700],
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _pickAndEnhance(context, mode: 'aggressive'),
                              icon: const Icon(Icons.auto_fix_high, size: 18),
                              label: const Text('AGGRESSIVE'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange[700],
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          controller.clear();
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('CLEAR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          minimumSize: const Size(double.infinity, 0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_fix_high,
                  size: 80,
                  color: Colors.cyan,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Select an image to enhance',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: () => _pickAndEnhance(context, mode: 'normal'),
                  icon: const Icon(Icons.auto_fix_normal),
                  label: const Text('PICK IMAGE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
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
