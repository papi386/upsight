import 'package:flutter/material.dart';
import '../services/background_removal_service.dart';
import '../services/database_service.dart';
import '../models/processed_image.dart';

class BackgroundRemovalController with ChangeNotifier {
  final BackgroundRemovalService _service = BackgroundRemovalService();
  final DatabaseService _db = DatabaseService();

  bool _isProcessing = false;
  String? _errorMessage;

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  Future<ProcessedImage?> removeBackground(String imagePath, String userId) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Remove background using the API
      final processedPath = await _service.removeBackground(imagePath);

      // Create ProcessedImage object
      final processedImage = ProcessedImage(
        imagePath: processedPath,
        type: 2,
        processedAt: DateTime.now().millisecondsSinceEpoch,
      );

      // Save to database
      final id = await _db.insertImage(userId, processedImage);

      // Log the action
      await _db.logAction(userId, 'background_removal');

      _isProcessing = false;
      notifyListeners();

      return ProcessedImage(
        id: id,
        imagePath: processedPath,
        type: 2,
        processedAt: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}