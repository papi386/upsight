import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

class ImageCropScreen extends StatefulWidget {
  final File image;

  const ImageCropScreen({super.key, required this.image});

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  Offset? _start;
  Offset? _end;
  img.Image? _decodedImage;
  Size? _displaySize;
  Offset? _displayOffset;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    final bytes = await widget.image.readAsBytes();
    final decoded = img.decodeImage(bytes);
    setState(() {
      _decodedImage = decoded;
    });
    print('🖼️ Image loaded: ${_decodedImage!.width}x${_decodedImage!.height}');
  }

  void _calculateDisplayMetrics(Size containerSize) {
    if (_decodedImage == null) return;

    final imageWidth = _decodedImage!.width.toDouble();
    final imageHeight = _decodedImage!.height.toDouble();
    final containerWidth = containerSize.width;
    final containerHeight = containerSize.height;

    final imageAspect = imageWidth / imageHeight;
    final containerAspect = containerWidth / containerHeight;

    double displayWidth, displayHeight;
    double offsetX, offsetY;

    if (imageAspect > containerAspect) {
      // Image is wider
      displayWidth = containerWidth;
      displayHeight = containerWidth / imageAspect;
      offsetX = 0;
      offsetY = (containerHeight - displayHeight) / 2;
    } else {
      // Image is taller
      displayHeight = containerHeight;
      displayWidth = containerHeight * imageAspect;
      offsetX = (containerWidth - displayWidth) / 2;
      offsetY = 0;
    }

    _displaySize = Size(displayWidth, displayHeight);
    _displayOffset = Offset(offsetX, offsetY);

    print('📐 Display size: $displayWidth x $displayHeight');
    print('📐 Display offset: $offsetX, $offsetY');
  }

  Offset _constrainToImage(Offset point, Size containerSize) {
    if (_displaySize == null || _displayOffset == null) return point;

    final left = _displayOffset!.dx;
    final top = _displayOffset!.dy;
    final right = left + _displaySize!.width;
    final bottom = top + _displaySize!.height;

    return Offset(
      point.dx.clamp(left, right),
      point.dy.clamp(top, bottom),
    );
  }

  bool _isValidSelection() {
    if (_start == null || _end == null) return false;
    final dx = (_end!.dx - _start!.dx).abs();
    final dy = (_end!.dy - _start!.dy).abs();
    return dx >= 30 && dy >= 30; // Minimum 30x30 pixels
  }

  Rect? _getImageCropRect() {
    if (_start == null || _end == null || _decodedImage == null) {
      print('❌ Missing data');
      return null;
    }

    if (_displaySize == null || _displayOffset == null) {
      print('❌ Display metrics not calculated');
      return null;
    }

    print('👆 Start: $_start, End: $_end');

    // Convert screen coordinates to image coordinates
    final scaleX = _decodedImage!.width / _displaySize!.width;
    final scaleY = _decodedImage!.height / _displaySize!.height;

    print('📏 Scale: $scaleX x $scaleY');

    // Get selection in display coordinates (relative to displayed image)
    final displayLeft = (_start!.dx - _displayOffset!.dx).clamp(0.0, _displaySize!.width);
    final displayTop = (_start!.dy - _displayOffset!.dy).clamp(0.0, _displaySize!.height);
    final displayRight = (_end!.dx - _displayOffset!.dx).clamp(0.0, _displaySize!.width);
    final displayBottom = (_end!.dy - _displayOffset!.dy).clamp(0.0, _displaySize!.height);

    final displayWidth = (displayRight - displayLeft).abs();
    final displayHeight = (displayBottom - displayTop).abs();

    print('📱 Display coords: left=$displayLeft, top=$displayTop, w=$displayWidth, h=$displayHeight');

    // Convert to image coordinates
    final imageX = (displayLeft * scaleX).round();
    final imageY = (displayTop * scaleY).round();
    final imageW = (displayWidth * scaleX).round();
    final imageH = (displayHeight * scaleY).round();

    print('🖼️ Image coords: x=$imageX, y=$imageY, w=$imageW, h=$imageH');

    // Final validation
    if (imageW < 10 || imageH < 10) {
      print('❌ Selection too small: ${imageW}x$imageH');
      return null;
    }

    if (imageX < 0 || imageY < 0 ||
        imageX + imageW > _decodedImage!.width ||
        imageY + imageH > _decodedImage!.height) {
      print('❌ Out of bounds');
      return null;
    }

    return Rect.fromLTWH(imageX.toDouble(), imageY.toDouble(), imageW.toDouble(), imageH.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('SELECT AREA',
            style: TextStyle(color: Colors.cyan, fontFamily: 'Retro')),
        actions: [
          if (_isValidSelection())
            IconButton(
              icon: const Icon(Icons.check, color: Colors.cyan),
              onPressed: () {
                final rect = _getImageCropRect();
                if (rect != null) {
                  print('✅ Returning crop rect: $rect');
                  Navigator.pop(context, rect);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invalid selection. Please select a larger area.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _calculateDisplayMetrics(constraints.biggest);

          return Stack(
            children: [
              GestureDetector(
                onPanStart: (details) {
                  final constrained = _constrainToImage(details.localPosition, constraints.biggest);
                  setState(() {
                    _start = constrained;
                    _end = constrained;
                  });
                  print('👆 Pan start: $constrained');
                },
                onPanUpdate: (details) {
                  final constrained = _constrainToImage(details.localPosition, constraints.biggest);
                  setState(() {
                    _end = constrained;
                  });
                },
                onPanEnd: (details) {
                  print('👆 Pan end: Start=$_start, End=$_end');
                },
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: _decodedImage == null
                        ? const CircularProgressIndicator(color: Colors.cyan)
                        : Image.file(widget.image, fit: BoxFit.contain),
                  ),
                ),
              ),
              if (_start != null && _end != null)
                CustomPaint(
                  painter: CropPainter(_start!, _end!),
                  child: Container(),
                ),
              if (_start == null)
                Positioned(
                  bottom: 40,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.cyan, width: 2),
                    ),
                    child: const Text(
                      'Drag to select the object you want to search',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.cyan, fontSize: 14),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class CropPainter extends CustomPainter {
  final Offset start;
  final Offset end;

  CropPainter(this.start, this.end);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromPoints(start, end);

    // Darken outside selection
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.6);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, rect.top), overlayPaint);
    canvas.drawRect(Rect.fromLTWH(0, rect.top, rect.left, rect.height), overlayPaint);
    canvas.drawRect(Rect.fromLTWH(rect.right, rect.top, size.width - rect.right, rect.height), overlayPaint);
    canvas.drawRect(Rect.fromLTWH(0, rect.bottom, size.width, size.height - rect.bottom), overlayPaint);

    // Highlight selection
    final selectionPaint = Paint()
      ..color = Colors.cyan.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRect(rect, selectionPaint);
    canvas.drawRect(rect, borderPaint);

    // Corner handles
    final handlePaint = Paint()..color = Colors.cyan;
    final handleSize = 12.0;
    canvas.drawCircle(Offset(rect.left, rect.top), handleSize, handlePaint);
    canvas.drawCircle(Offset(rect.right, rect.top), handleSize, handlePaint);
    canvas.drawCircle(Offset(rect.left, rect.bottom), handleSize, handlePaint);
    canvas.drawCircle(Offset(rect.right, rect.bottom), handleSize, handlePaint);

    // Show dimensions
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${rect.width.abs().toInt()} × ${rect.height.abs().toInt()}',
        style: const TextStyle(
          color: Colors.cyan,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(color: Colors.black, offset: Offset(2, 2), blurRadius: 4),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        rect.center.dx - textPainter.width / 2,
        rect.center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(CropPainter oldDelegate) => true;
}