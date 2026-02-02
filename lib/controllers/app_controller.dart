import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/face_auth_service.dart';
import '../services/image_processing_service.dart';
import '../models/user.dart';
import '../models/processed_image.dart';
import '../services/database_service.dart';

class AppController with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FaceAuthService _faceAuth = FaceAuthService();
  final ImageProcessingService _imageService = ImageProcessingService();

  User? _currentUser;
  bool _isLoading = false;
  List<ProcessedImage> _galleryItems = [];

  User? get user => _currentUser;
  bool get isLoading => _isLoading;
  List<ProcessedImage> get galleryItems => _galleryItems;

  Future<void> initApp() async {
    _currentUser = await _authService.getCurrentUser();
    notifyListeners();
  }

  Future<bool> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    final success = await _authService.loginWithEmail(email, password);
    if (success) {
      _currentUser = await _authService.getCurrentUser();
    }
    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> signupWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    final success = await _authService.signupWithEmail(email, password);
    if (success) {
      _currentUser = await _authService.getCurrentUser();
    }
    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<bool> loginWithFace() async {
    _isLoading = true;
    notifyListeners();
    final captured = await _faceAuth.captureFaceSignature();
    final user = await _authService.getCurrentUser();
    if (user?.faceSignature != null && captured != null) {
      if (_faceAuth.verify(user!.faceSignature!, captured)) {
        _currentUser = user;
        notifyListeners();
        _isLoading = false;
        return true;
      }
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> signupWithFace() async {
    _isLoading = true;
    notifyListeners();
    final faceSig = await _faceAuth.captureFaceSignature();
    if (faceSig == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }
    final userId = 'upsight_user_${DateTime.now().millisecondsSinceEpoch}';
    final user =
        User(id: userId, faceSignature: faceSig, createdAt: DateTime.now());
    await _authService.saveUser(user);
    _currentUser = user;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> loadGallery(TreatmentType type) async {
    if (_currentUser == null) return;
    final db = DatabaseService();
    _galleryItems = type == TreatmentType.original
        ? await db.getAllImages(_currentUser!.id)
        : await db.getImagesByType(_currentUser!.id, type.index);
    notifyListeners();
  }

  Future<ProcessedImage> extractTextFromImage(String path) async {
    if (_currentUser == null) throw Exception('Not logged in');
    final result = await _imageService.extractText(path);
    final db = DatabaseService();
    final id = await db.insertImage(_currentUser!.id, result); // ← pass user ID
    return ProcessedImage(
      id: id,
      imagePath: result.imagePath,
      extractedText: result.extractedText,
      type: result.type,
      processedAt: result.processedAt,
    );
  }
}
