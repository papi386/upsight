/*

import 'dart:io';
//import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class BackgroundRemovalService {
  Interpreter? _interpreter;

  Future<void> loadModel() async {
    try {
      // Download model from:
      // https://tfhub.dev/sayakpaul/lite-model/deeplabv3-mobilenetv2/1/default/1
      _interpreter =
          await Interpreter.fromAsset('assets/models/deeplabv3.tflite');
      print('✅ TFLite model loaded');
    } catch (e) {
      print('❌ Error loading model: $e');
      rethrow;
    }
  }

  Future<File> removeBackground(File imageFile) async {
    if (_interpreter == null) await loadModel();

    print('🎭 Starting TFLite background removal...');

    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes)!;

    // Resize to model input size (257x257 for DeepLabV3)
    final resized = img.copyResize(image, width: 257, height: 257);

    // Convert to input tensor
    final input = _imageToByteListFloat32(resized);

    // Prepare output tensor (257x257x21 for DeepLabV3)
    final output = List.generate(
      1,
      (_) => List.generate(
        257,
        (_) => List.generate(
          257,
          (_) => List.filled(21, 0.0),
        ),
      ),
    );

    // Run inference
    _interpreter!.run(input, output);

    // Process output to create mask
    final mask = _createMaskFromOutput(output[0]);

    // Apply mask to original image
    final result = _applyMask(image, mask);

    // Save
    final dir = await getApplicationDocumentsDirectory();
    final outputPath =
        '${dir.path}/nobg_tflite_${DateTime.now().millisecondsSinceEpoch}.png';
    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(img.encodePng(result));

    print('🎭 TFLite background removal complete');

    return outputFile;
  }

  // ✅ Fixed: Return proper nested List structure
  List<List<List<List<double>>>> _imageToByteListFloat32(img.Image image) {
    final inputSize = 257;

    // Create 4D array: [1, 257, 257, 3]
    final input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = image.getPixel(x, y);
            // Normalize to [-1, 1]
            return [
              (pixel.r / 127.5) - 1.0,
              (pixel.g / 127.5) - 1.0,
              (pixel.b / 127.5) - 1.0,
            ];
          },
        ),
      ),
    );

    return input;
  }

  List<List<bool>> _createMaskFromOutput(List output) {
    final mask = List.generate(257, (_) => List.filled(257, false));

    for (int y = 0; y < 257; y++) {
      for (int x = 0; x < 257; x++) {
        // Get class with highest probability
        final classes = output[y][x] as List;
        int maxClass = 0;
        double maxProb = classes[0];

        for (int c = 1; c < classes.length; c++) {
          if (classes[c] > maxProb) {
            maxProb = classes[c];
            maxClass = c;
          }
        }

        // Class 15 is "person" in PASCAL VOC dataset
        // Adjust based on your model
        mask[y][x] = maxClass == 15;
      }
    }

    return mask;
  }

  img.Image _applyMask(img.Image original, List<List<bool>> mask) {
    final output = img.Image(width: original.width, height: original.height);

    for (int y = 0; y < original.height; y++) {
      for (int x = 0; x < original.width; x++) {
        // Scale mask coordinates to match original image
        final maskY = (y * 257 / original.height).floor().clamp(0, 256);
        final maskX = (x * 257 / original.width).floor().clamp(0, 256);

        final pixel = original.getPixel(x, y);

        if (mask[maskY][maskX]) {
          // Keep foreground
          output.setPixel(x, y, pixel);
        } else {
          // Make background transparent
          output.setPixelRgba(x, y, 0, 0, 0, 0);
        }
      }
    }

    return output;
  }

  void dispose() {
    _interpreter?.close();
  }
}
*/
