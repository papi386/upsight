import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceAuthService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> captureFaceSignature() async {
    final faceDetector = FaceDetector(options: FaceDetectorOptions());
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image == null) return null;

      final inputImage = InputImage.fromFilePath(image.path);
      final faces = await faceDetector.processImage(inputImage);
      faceDetector.close();

      if (faces.isEmpty) return null;
      // Simulate signature based on face count + timestamp
      return 'face_sig_${faces.length}_${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      return null;
    }
  }

  bool verify(String stored, String captured) {
    // In real app: compare embeddings
    return stored.startsWith('face_sig_') && captured.startsWith('face_sig_');
  }
}
