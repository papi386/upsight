import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:upsight/utils/permission.dart';

class TreatmentPage extends StatefulWidget {
  final String title;
  final Future<void> Function(String path) onImageSelected;

  const TreatmentPage(
      {super.key, required this.title, required this.onImageSelected});

  @override
  State<TreatmentPage> createState() => _TreatmentPageState();
}

class _TreatmentPageState extends State<TreatmentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.title,
            style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                side: BorderSide(color: Colors.cyan, width: 2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final granted = await PermissionUtil.requestCameraAndStorage();
                if (!granted) return;

                final picker = ImagePicker();
                final image =
                    await picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  widget.onImageSelected(image.path);
                }
              },
              child: Text(
                'SELECT IMAGE',
                style: TextStyle(color: Colors.cyan, fontFamily: 'Retro'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
