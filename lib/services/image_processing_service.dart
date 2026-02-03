import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/processed_image.dart';

class ImageProcessingService {
  Future<ProcessedImage> extractText(String imagePath) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(imagePath);

    final result = await textRecognizer.processImage(inputImage);
    textRecognizer.close();

    return ProcessedImage(
      id: null, // let AUTOINCREMENT handle it
      imagePath: imagePath,
      extractedText: result.text,
      type: TreatmentType.text.index, // 0
      processedAt: DateTime.now().millisecondsSinceEpoch, // int, not DateTime
    );
  }
}