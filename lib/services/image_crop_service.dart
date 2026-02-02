import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class ImageCropService {
  Future<File> crop(File imageFile, Rect cropRect) async {
    print('✂️ Starting crop with rect: $cropRect'); // ✅ Debug log

    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Failed to decode image');
    }

    print('✂️ Original image size: ${image.width}x${image.height}'); // ✅ Debug log
    print('✂️ Crop rect - Left: ${cropRect.left}, Top: ${cropRect.top}, Width: ${cropRect.width}, Height: ${cropRect.height}'); // ✅ Debug

    final x = cropRect.left.round();
    final y = cropRect.top.round();
    final w = cropRect.width.round();
    final h = cropRect.height.round();

    print('✂️ Rounded coordinates - x: $x, y: $y, w: $w, h: $h'); // ✅ Debug log

    // ✅ Validate coordinates
    if (x < 0 || y < 0 || w <= 0 || h <= 0) {
      throw Exception('Invalid crop coordinates: x=$x, y=$y, w=$w, h=$h');
    }

    if (x + w > image.width || y + h > image.height) {
      throw Exception('Crop area exceeds image bounds. Image: ${image.width}x${image.height}, Crop: x=$x, y=$y, w=$w, h=$h');
    }

    final cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);

    print('✂️ Cropped image size: ${cropped.width}x${cropped.height}'); // ✅ Debug log

    final dir = await getApplicationDocumentsDirectory();
    final outputPath = '${dir.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final outputFile = File(outputPath);

    await outputFile.writeAsBytes(img.encodeJpg(cropped, quality: 90));

    final fileSize = await outputFile.length();
    print('✂️ Cropped image saved: ${outputFile.path}'); // ✅ Debug log
    print('✂️ File size: $fileSize bytes'); // ✅ Debug log

    return outputFile;
  }
}