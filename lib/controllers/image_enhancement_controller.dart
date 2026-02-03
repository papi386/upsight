import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../services/image_enhancement_service.dart';
import '../services/database_service.dart';
import '../models/processed_image.dart';
import 'app_controller.dart';

class ImageEnhancementController with ChangeNotifier {
  File? _original;
  File? _enhanced;
  bool _isProcessing = false;
  String? _error;

  final ImageEnhancementService _service = ImageEnhancementService();
  final DatabaseService _db = DatabaseService();

  File? get original => _original;
  File? get enhanced => _enhanced;
  bool get isProcessing => _isProcessing;
  String? get error => _error;

  Future<void> enhanceImage(BuildContext context, File file, String userId,
      {String mode = 'normal'}) async {
    _original = file;
    _enhanced = null;
    _error = null;
    _isProcessing = true;
    notifyListeners();

    try {
      switch (mode) {
        case 'aggressive':
          _enhanced = await _service.enhanceImageAggressive(file);
          break;
        case 'simple':
          _enhanced = await _service.enhanceImageSimple(file);
          break;
        default:
          _enhanced = await _service.enhanceImage(file);
      }

      print('✅ Enhancement completed ($mode mode)');

      if (_enhanced != null) {
        final processed = ProcessedImage(
          id: null,
          imagePath: _enhanced!.path,
          type: TreatmentType.enhanced.index,
          processedAt: DateTime.now().millisecondsSinceEpoch,
        );

        await _db.insertImage(userId, processed);
        print('✅ Saved to database');

        // ← log the action so stats update
        if (context.mounted) {
          await Provider.of<AppController>(context, listen: false)
              .logAction('enhancement');
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Image enhanced and saved! (${mode.toUpperCase()} mode)'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _error = e.toString();
      print('❌ Enhancement error: $_error');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Enhancement failed: $_error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void clear() {
    _original = null;
    _enhanced = null;
    _error = null;
    _isProcessing = false;
    notifyListeners();
  }
}