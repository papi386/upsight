import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/processed_image.dart';

class ImageProcessingService {
  Future<ProcessedImage> extractText(String imagePath) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(imagePath);

    // ✅ CORRECT METHOD NAME FOR v0.11.0
    final result = await textRecognizer.processImage(inputImage);

    textRecognizer.close();
    return ProcessedImage(
      id: 0,
      imagePath: imagePath,
      extractedText: result.text,
      type: TreatmentType.text,
      processedAt: DateTime.now(),
    );
  }
}
