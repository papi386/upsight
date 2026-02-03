import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../services/visual_search_service.dart';
import 'app_controller.dart';

class VisualSearchController with ChangeNotifier {
  File? _selectedImage;
  String? _lensUrl;
  bool _isProcessing = false;

  final VisualSearchService _service = VisualSearchService();

  File? get selectedImage => _selectedImage;
  String? get lensUrl => _lensUrl;
  bool get loading => _isProcessing;

  Future<void> search(BuildContext context, File file) async {
    _selectedImage = file;
    _lensUrl = null;
    _isProcessing = true;
    notifyListeners();

    try {
      _lensUrl = await _service.performVisualSearch(file);

      // ← log the action
      if (context.mounted) {
        await Provider.of<AppController>(context, listen: false)
            .logAction('visual_search');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Search failed: $e')),
      );
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}