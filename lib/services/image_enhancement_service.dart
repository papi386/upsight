import 'dart:io';
import 'dart:typed_data';
import 'package:opencv_dart/opencv_dart.dart' as cv;
import 'package:path_provider/path_provider.dart';

class ImageEnhancementService {
  /// Enhance image with multiple techniques
  Future<File> enhanceImage(File imageFile) async {
    print('🎨 Starting OpenCV enhancement...');

    try {
      // Read image
      final bytes = await imageFile.readAsBytes();
      final mat = cv.imdecode(bytes, cv.IMREAD_COLOR);

      print('🎨 Image loaded: ${mat.cols}x${mat.rows}');

      // Apply enhancement pipeline
      var enhanced = mat.clone();

      // Step 1: Denoise
      enhanced = _denoise(enhanced);
      print('🎨 Denoising complete');

      // Step 2: Sharpen
      enhanced = _sharpen(enhanced);
      print('🎨 Sharpening complete');

      // Step 3: Adjust brightness and contrast
      enhanced = _adjustBrightnessContrast(enhanced);
      print('🎨 Brightness/contrast adjustment complete');

      // Save enhanced image
      final dir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${dir.path}/enhanced_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Encode with high quality
      final params = cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, 95]);
      final result = cv.imencode('.jpg', enhanced, params: params);

      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(result.$2);

      // Cleanup
      mat.dispose();
      enhanced.dispose();
      params.dispose();

      final fileSize = await outputFile.length();
      print('🎨 Enhanced image saved: $outputPath');
      print('🎨 File size: $fileSize bytes');

      return outputFile;
    } catch (e) {
      print('❌ Enhancement error: $e');
      rethrow;
    }
  }

  /// Remove noise from image
  cv.Mat _denoise(cv.Mat src) {
    try {
      // Fast Non-Local Means Denoising for color images
      return cv.fastNlMeansDenoisingColored(
        src,
        h: 3,
        hColor: 3,
        templateWindowSize: 7,
        searchWindowSize: 21,
      );
    } catch (e) {
      print('⚠️ Denoising failed, skipping: $e');
      return src.clone();
    }
  }

  /// Sharpen image using convolution
  cv.Mat _sharpen(cv.Mat src) {
    try {
      // Create sharpening kernel
      // [-1, -1, -1]
      // [-1,  9, -1]
      // [-1, -1, -1]
      final kernel = cv.Mat.create(
        rows: 3,
        cols: 3,
        type: cv.MatType.CV_32FC1, // ✅ Fixed: Use CV_32FC1
      );

      final kernelData = Float32List.fromList([
        -1.0,
        -1.0,
        -1.0,
        -1.0,
        9.0,
        -1.0,
        -1.0,
        -1.0,
        -1.0,
      ]);

      // Fill kernel with data
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          kernel.set<double>(i, j, kernelData[i * 3 + j]);
        }
      }

      // Apply filter
      final anchor = cv.Point(-1, -1); // ✅ Fixed: Use cv.Point
      final sharpened = cv.filter2D(src, -1, kernel, anchor: anchor, delta: 0);

      // Cleanup
      kernel.dispose();

      return sharpened;
    } catch (e) {
      print('⚠️ Sharpening failed, skipping: $e');
      return src.clone();
    }
  }

  /// Adjust overall brightness and contrast
  cv.Mat _adjustBrightnessContrast(cv.Mat src) {
    try {
      // alpha controls contrast (1.0-3.0)
      // beta controls brightness (-100 to 100)
      return cv.convertScaleAbs(src, alpha: 1.2, beta: 10.0);
    } catch (e) {
      print('⚠️ Brightness/contrast adjustment failed, skipping: $e');
      return src.clone();
    }
  }

  /// Alternative: More aggressive enhancement
  Future<File> enhanceImageAggressive(File imageFile) async {
    print('🎨 Starting aggressive enhancement...');

    try {
      final bytes = await imageFile.readAsBytes();
      final mat = cv.imdecode(bytes, cv.IMREAD_COLOR);

      var enhanced = mat.clone();

      // Stronger denoising
      try {
        enhanced = cv.fastNlMeansDenoisingColored(
          enhanced,
          h: 10,
          hColor: 10,
          templateWindowSize: 7,
          searchWindowSize: 21,
        );
        print('🎨 Aggressive denoising complete');
      } catch (e) {
        print('⚠️ Aggressive denoising failed: $e');
      }

      // More aggressive sharpening
      try {
        final kernel = cv.Mat.create(
          rows: 3,
          cols: 3,
          type: cv.MatType.CV_32FC1, // ✅ Fixed
        );
        final kernelData = Float32List.fromList([
          -1.5,
          -1.5,
          -1.5,
          -1.5,
          13.0,
          -1.5,
          -1.5,
          -1.5,
          -1.5,
        ]);

        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 3; j++) {
            kernel.set<double>(i, j, kernelData[i * 3 + j]);
          }
        }

        final anchor = cv.Point(-1, -1); // ✅ Fixed
        final temp = enhanced;
        enhanced = cv.filter2D(enhanced, -1, kernel, anchor: anchor, delta: 0);
        temp.dispose();
        kernel.dispose();

        print('🎨 Aggressive sharpening complete');
      } catch (e) {
        print('⚠️ Aggressive sharpening failed: $e');
      }

      // Higher contrast/brightness
      try {
        final temp = enhanced;
        enhanced = cv.convertScaleAbs(enhanced, alpha: 1.4, beta: 15.0);
        temp.dispose();

        print('🎨 Aggressive brightness/contrast complete');
      } catch (e) {
        print('⚠️ Aggressive brightness/contrast failed: $e');
      }

      // Save
      final dir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${dir.path}/enhanced_aggressive_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final params = cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, 95]);
      final encoded = cv.imencode('.jpg', enhanced, params: params);
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(encoded.$2);

      // Cleanup
      mat.dispose();
      enhanced.dispose();
      params.dispose();

      print('🎨 Aggressive enhancement complete');

      return outputFile;
    } catch (e) {
      print('❌ Aggressive enhancement error: $e');
      rethrow;
    }
  }

  /// Simple brightness/contrast enhancement (fast fallback)
  Future<File> enhanceImageSimple(File imageFile) async {
    print('🎨 Starting simple enhancement...');

    try {
      final bytes = await imageFile.readAsBytes();
      final mat = cv.imdecode(bytes, cv.IMREAD_COLOR);

      // Just adjust brightness and contrast
      final enhanced = cv.convertScaleAbs(mat, alpha: 1.2, beta: 10.0);

      // Save
      final dir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${dir.path}/enhanced_simple_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final params = cv.VecI32.fromList([cv.IMWRITE_JPEG_QUALITY, 95]);
      final result = cv.imencode('.jpg', enhanced, params: params);
      final outputFile = File(outputPath);
      await outputFile.writeAsBytes(result.$2);

      // Cleanup
      mat.dispose();
      enhanced.dispose();
      params.dispose();

      print('🎨 Simple enhancement complete');

      return outputFile;
    } catch (e) {
      print('❌ Simple enhancement error: $e');
      rethrow;
    }
  }
}
