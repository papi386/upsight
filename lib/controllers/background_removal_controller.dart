/*

import 'package:flutter/material.dart';
import 'dart:io';
import '../services/background_removal_service.dart';
import '../models/processed_image.dart';
import '../services/database_service.dart';

class BackgroundRemovalController with ChangeNotifier {
  File? _original;
  File? _noBg;
  bool _isProcessing = false;
  String? _error;

  final BackgroundRemovalService _service = BackgroundRemovalService();

  File? get original => _original;
  File? get noBg => _noBg;
  bool get isProcessing => _isProcessing;
  String? get error => _error;

  // ✅ Add BuildContext as first parameter
  Future<void> processImage(
      BuildContext context, File file, String userId) async {
    _original = file;
    _noBg = null;
    _error = null;
    _isProcessing = true;
    notifyListeners();

    try {
      _noBg = await _service.removeBackground(file);
      final processed = ProcessedImage(
        //id: 0,
        imagePath: _noBg!.path,
        type: TreatmentType.background,
        processedAt: DateTime.now(),
      );
      final db = DatabaseService();
      await db.insertImage(userId, processed);
    } catch (e) {
      _error = e.toString();
      // ✅ Now 'context' is defined — no ! needed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Background removal failed: $_error')),
      );
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}
*/
