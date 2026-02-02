import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
//import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';

class RecognizerScreen extends StatefulWidget {
  const RecognizerScreen({super.key});

  @override
  State<RecognizerScreen> createState() => _RecognizerScreenState();
}

class _RecognizerScreenState extends State<RecognizerScreen> {
  File? _selectedFile;
  String _recognizedText = '';
  bool _isProcessing = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      _selectedFile = File(picked.path);
      _recognizedText = '';
      _isProcessing = true;
    });

    if (!kIsWeb) {
      try {
        final controller = Provider.of<AppController>(context, listen: false);
        final result =
            await controller.extractTextFromImage(_selectedFile!.path);
        setState(() {
          _recognizedText = result.extractedText ?? '';
        });
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('OCR failed: $e')));
      }
    }

    setState(() {
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('TEXT EXTRACTION',
            style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
        actions: [
          IconButton(
            onPressed: _pickImage,
            icon: Icon(Icons.folder_open, color: Colors.cyan),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border:
                      Border.all(color: Colors.cyan.withOpacity(0.5), width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _selectedFile != null
                    ? Image.file(_selectedFile!, fit: BoxFit.contain)
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.text_snippet,
                                size: 60, color: Colors.cyan),
                            const SizedBox(height: 12),
                            Text(
                              'Select an image to extract text',
                              style: TextStyle(
                                  color: Colors.white70, fontFamily: 'Retro'),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isProcessing)
              LinearProgressIndicator(color: Colors.cyan)
            else if (_recognizedText.isNotEmpty)
              Expanded(
                child: TextField(
                  readOnly: true,
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    hintText: 'Recognized text...',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  controller: TextEditingController(text: _recognizedText),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
