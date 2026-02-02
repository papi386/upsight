/*

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/background_removal_controller.dart';
import '../../controllers/app_controller.dart'; // ← ADD THIS IMPORT

class BackgroundRemovalScreen extends StatefulWidget {
  const BackgroundRemovalScreen({super.key});

  @override
  State<BackgroundRemovalScreen> createState() =>
      _BackgroundRemovalScreenState();
}

class _BackgroundRemovalScreenState extends State<BackgroundRemovalScreen> {
  late BackgroundRemovalController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BackgroundRemovalController();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    // ✅ Exit early if widget is no longer in the tree
    if (!mounted) return;

    if (picked != null) {
      final appController = Provider.of<AppController>(context, listen: false);
      final userId = appController.user?.id;

      if (userId == null) {
        if (mounted) {
          // ✅ Safe to use context
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You must be logged in')),
          );
        }
        return;
      }

      await _controller.processImage(
        context,
        File(picked.path),
        userId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text('BACKGROUND REMOVAL',
              style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
          actions: [
            IconButton(
                onPressed: _pickImage,
                icon: Icon(Icons.folder_open, color: Colors.cyan))
          ],
        ),
        body: Consumer<BackgroundRemovalController>(
          builder: (context, controller, child) {
            if (controller.isProcessing) {
              return Center(
                  child: CircularProgressIndicator(color: Colors.cyan));
            }
            if (controller.noBg != null) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                              child: Image.file(controller.original!,
                                  fit: BoxFit.contain)),
                          VerticalDivider(color: Colors.cyan),
                          Expanded(
                              child: Image.file(controller.noBg!,
                                  fit: BoxFit.contain)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan),
                      child: Text('SAVE',
                          style: TextStyle(
                              color: Colors.black, fontFamily: 'Retro')),
                    )
                  ],
                ),
              );
            }
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hide_image, size: 60, color: Colors.cyan),
                  const SizedBox(height: 16),
                  Text('Select an image to remove background',
                      style: TextStyle(color: Colors.white70)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
*/


/*
new vew
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/background_removal_controller.dart';
import '../../controllers/app_controller.dart';

class BackgroundRemovalScreen extends StatefulWidget {
  const BackgroundRemovalScreen({super.key});

  @override
  State<BackgroundRemovalScreen> createState() => _BackgroundRemovalScreenState();
}

class _BackgroundRemovalScreenState extends State<BackgroundRemovalScreen> {
  late BackgroundRemovalController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BackgroundRemovalController();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (!mounted) return;

    if (picked != null) {
      final appController = Provider.of<AppController>(context, listen: false);
      final userId = appController.user?.id;

      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You must be logged in'), backgroundColor: Color(0xFFD32F2F)),
          );
        }
        return;
      }

      await _controller.processImage(context, File(picked.path), userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text('BACKGROUND REMOVAL', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono', fontWeight: FontWeight.bold)),
          actions: [
            IconButton(onPressed: _pickImage, icon: Icon(Icons.folder_open, color: Colors.white))
          ],
        ),
        body: Consumer<BackgroundRemovalController>(
          builder: (context, controller, child) {
            if (controller.isProcessing) {
              return Center(child: CircularProgressIndicator(color: Colors.white));
            }
            if (controller.noBg != null) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: Image.file(controller.original!, fit: BoxFit.contain)),
                          VerticalDivider(color: Colors.white.withOpacity(0.3)),
                          Expanded(child: Image.file(controller.noBg!, fit: BoxFit.contain)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                      child: Text('SAVE', style: TextStyle(color: Colors.black, fontFamily: 'RobotoMono')),
                    )
                  ],
                ),
              );
            }
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hide_image, size: 60, color: Colors.white),
                  const SizedBox(height: 16),
                  Text('Select an image to remove background', style: TextStyle(color: Colors.white70, fontFamily: 'RobotoMono')),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
 */