import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class BackgroundRemovalService {
  // Using Remove.bg API (Free tier: 50 images/month)
  // Get your free API key from: https://www.remove.bg/api
  static const String _apiKey = 'N3ysSpW1G2VPCiDVDj6u6enh';
  static const String _apiUrl = 'https://api.remove.bg/v1.0/removebg';

  /// Remove background from image using Remove.bg API
  Future<String> removeBackground(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      // Read image as bytes
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      // Make API request
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'X-Api-Key': _apiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'image_file_b64': base64Image,
          'size': 'auto',
        }),
      );

      if (response.statusCode == 200) {
        // Save the result
        final outputDir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final outputPath = path.join(
          outputDir.path,
          'background_removed_$timestamp.png',
        );

        final outputFile = File(outputPath);
        await outputFile.writeAsBytes(response.bodyBytes);

        return outputPath;
      } else {
        final error = jsonDecode(response.body);
        throw Exception('API Error: ${error['errors']?[0]?['title'] ?? 'Unknown error'}');
      }
    } catch (e) {
      throw Exception('Failed to remove background: $e');
    }
  }

  /// Alternative: Using PhotoRoom API (Free tier available)
  /// Get API key from: https://www.photoroom.com/api
  Future<String> removeBackgroundPhotoRoom(String imagePath) async {
    const String photoRoomApiKey = 'YOUR_PHOTOROOM_API_KEY_HERE';
    const String photoRoomUrl = 'https://sdk.photoroom.com/v1/segment';

    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      var request = http.MultipartRequest('POST', Uri.parse(photoRoomUrl));
      request.headers['x-api-key'] = photoRoomApiKey;
      request.files.add(await http.MultipartFile.fromPath('image_file', imagePath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final outputDir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final outputPath = path.join(
          outputDir.path,
          'background_removed_$timestamp.png',
        );

        final outputFile = File(outputPath);
        await outputFile.writeAsBytes(response.bodyBytes);

        return outputPath;
      } else {
        throw Exception('PhotoRoom API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove background: $e');
    }
  }

  /// Free alternative using rembg library (no API key needed, but requires server)
  /// This would need a backend server running the rembg Python library
  Future<String> removeBackgroundLocal(String imagePath) async {
    // If you want to set up your own server:
    // 1. Install Python and pip
    // 2. Run: pip install rembg
    // 3. Create a simple Flask server that accepts images and returns processed images
    // 4. Deploy to a free service like Render.com or Railway.app

    const String localServerUrl = 'YOUR_BACKEND_SERVER_URL/remove-bg';

    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      var request = http.MultipartRequest('POST', Uri.parse(localServerUrl));
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final outputDir = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final outputPath = path.join(
          outputDir.path,
          'background_removed_$timestamp.png',
        );

        final outputFile = File(outputPath);
        await outputFile.writeAsBytes(response.bodyBytes);

        return outputPath;
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove background: $e');
    }
  }
}