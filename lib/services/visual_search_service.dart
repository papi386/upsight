import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class VisualSearchService {
  Future<String> performVisualSearch(File croppedImage) async {
    print('🌐 Starting image upload...'); // ✅ Debug

    try {
      final url = await _uploadImage(croppedImage);
      print('🌐 Image uploaded to: $url'); // ✅ Debug

      final lensUrl = 'https://lens.google.com/uploadbyurl?url=$url';
      print('🌐 Google Lens URL: $lensUrl'); // ✅ Debug

      return lensUrl;
    } catch (e) {
      print('❌ Upload failed: $e'); // ✅ Debug
      rethrow;
    }
  }

  Future<String> _uploadImage(File file) async {
    print('🌐 Uploading to tmpfiles.org...'); // ✅ Debug

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://tmpfiles.org/api/v1/upload'),
    );

    request.files.add(
      await http.MultipartFile.fromPath('file', file.path),
    );

    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception('Upload failed: ${response.statusCode}');
    }

    final body = await response.stream.bytesToString();
    print('🌐 tmpfiles response: $body'); // ✅ Debug

    final json = jsonDecode(body);

    if (json['status'] != 'success') {
      throw Exception('Upload unsuccessful: ${json['status']}');
    }

    // ✅ Parse the URL correctly
    final rawUrl = json['data']['url'] as String;
    // Example: "http://tmpfiles.org/21328702/cropped_1769451375498.jpg"

    // Convert to direct download URL
    final directUrl = rawUrl.replaceFirst('tmpfiles.org/', 'tmpfiles.org/dl/');
    // Result: "http://tmpfiles.org/dl/21328702/cropped_1769451375498.jpg"

    print('🌐 Direct download URL: $directUrl'); // ✅ Debug

    return directUrl;
  }
}