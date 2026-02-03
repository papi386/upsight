import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/face_auth_service.dart';
import '../services/image_processing_service.dart';
import '../services/database_service.dart';
import '../services/stat_service.dart';
import '../models/user.dart';
import '../models/processed_image.dart';
import '../models/app_stats.dart';

class AppController with ChangeNotifier {
  final AuthService            _authService  = AuthService();
  final FaceAuthService        _faceAuth     = FaceAuthService();
  final ImageProcessingService _imageService = ImageProcessingService();
  final DatabaseService        _db           = DatabaseService();
  final StatsService           _statsService = StatsService();

  User?     _currentUser;
  bool      _isLoading      = false;
  List<ProcessedImage> _galleryItems = [];
  AppStats  _stats          = const AppStats();

  User?                get user          => _currentUser;
  bool                 get isLoading     => _isLoading;
  List<ProcessedImage> get galleryItems  => _galleryItems;
  AppStats             get stats         => _stats;

  // ─── Init ─────────────────────────────────────────────────────
  Future<void> initApp() async {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _authService.getCurrentUser();

    // If someone is already logged in, log today's login + load stats
    if (_currentUser != null) {
      await _db.logAction(_currentUser!.id, 'login');
      await _loadStats();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadStats() async {
    if (_currentUser == null) return;
    _stats = await _statsService.loadStats(_currentUser!.id);
    notifyListeners();
  }

  // ─── Email Auth ───────────────────────────────────────────────
  Future<bool> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.loginWithEmail(email, password);
    if (success) {
      _currentUser = await _authService.getCurrentUser();
      // log + stats
      await _db.logAction(_currentUser!.id, 'login');
      await _loadStats();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  /// ← username is now required
  Future<bool> signupWithEmail(String email, String password, String username) async {
    _isLoading = true;
    notifyListeners();

    final success = await _authService.signupWithEmail(email, password, username);
    if (success) {
      _currentUser = await _authService.getCurrentUser();
      await _db.logAction(_currentUser!.id, 'login');
      await _loadStats();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  // ─── Face Auth ────────────────────────────────────────────────
  Future<bool> loginWithFace() async {
    _isLoading = true;
    notifyListeners();

    final captured = await _faceAuth.captureFaceSignature();
    final user     = await _authService.getCurrentUser();

    if (user?.faceSignature != null && captured != null) {
      if (_faceAuth.verify(user!.faceSignature!, captured)) {
        _currentUser = user;
        await _db.logAction(_currentUser!.id, 'login');
        await _loadStats();
        _isLoading = false;
        notifyListeners();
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
    final user = User(
      id:            userId,
      username:      'User_$userId',   // fallback name for face-only signup
      faceSignature: faceSig,
      createdAt:     DateTime.now(),
    );

    await _authService.saveUser(user);
    await _db.updateFaceSignature(userId, faceSig);
    await _db.logAction(userId, 'login');

    _currentUser = user;
    await _loadStats();
    _isLoading = false;
    notifyListeners();
  }

  // ─── Logout ───────────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _stats       = const AppStats();
    notifyListeners();
  }

  // ─── Gallery ──────────────────────────────────────────────────
  Future<void> loadGallery(TreatmentType type) async {
    if (_currentUser == null) return;

    _galleryItems = type == TreatmentType.original
        ? await _db.getAllImages(_currentUser!.id)
        : await _db.getImagesByType(_currentUser!.id, type.index);

    notifyListeners();
  }

  // ─── OCR ──────────────────────────────────────────────────────
  Future<ProcessedImage> extractTextFromImage(String path) async {
    if (_currentUser == null) throw Exception('Not logged in');

    final result = await _imageService.extractText(path);
    final id     = await _db.insertImage(_currentUser!.id, result);

    // ← log the action
    await logAction('text_extraction');

    return ProcessedImage(
      id:            id,
      imagePath:     result.imagePath,
      extractedText: result.extractedText,
      type:          result.type,
      processedAt:   result.processedAt,
    );
  }

  // ─── Activity logging (call this from any controller after an action) ──
  /// Generic helper.  Pass one of:
  ///   text_extraction | enhancement | visual_search | crop | background_removal
  Future<void> logAction(String action) async {
    if (_currentUser == null) return;
    await _db.logAction(_currentUser!.id, action);
    await _loadStats();   // refresh numbers immediately
  }

  // ─── Avatar ───────────────────────────────────────────────────
  Future<void> updateAvatar(String newPath) async {
    if (_currentUser == null) return;
    await _db.updateAvatar(_currentUser!.id, newPath);

    // update in-memory user so the UI refreshes without re-fetching
    _currentUser = User(
      id:            _currentUser!.id,
      email:         _currentUser!.email,
      username:      _currentUser!.username,
      faceSignature: _currentUser!.faceSignature,
      avatarPath:    newPath,
      createdAt:     _currentUser!.createdAt,
    );
    notifyListeners();
  }
}