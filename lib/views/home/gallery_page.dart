import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../models/processed_image.dart';

class GalleryPage extends StatefulWidget {
  final TreatmentType type;
  final String title;

  const GalleryPage({super.key, required this.type, required this.title});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final ScrollController _scrollController = ScrollController();
  List<ProcessedImage> _allImages = [];
  List<ProcessedImage> _displayedImages = [];
  bool _isLoading = false;
  bool _hasMore = true;
  static const int _itemsPerPage = 10;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialImages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      _loadMoreImages();
    }
  }

  Future<void> _loadInitialImages() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final controller = Provider.of<AppController>(context, listen: false);
    await controller.loadGallery(widget.type);

    setState(() {
      _allImages = List.from(controller.galleryItems);
      _currentPage = 0;
      _displayedImages = _allImages.take(_itemsPerPage).toList();
      _hasMore = _allImages.length > _itemsPerPage;
      _isLoading = false;
    });
  }

  void _loadMoreImages() {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
    });

    final nextPage = _currentPage + 1;
    final startIndex = nextPage * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, _allImages.length);

    if (startIndex < _allImages.length) {
      setState(() {
        _displayedImages.addAll(_allImages.sublist(startIndex, endIndex));
        _currentPage = nextPage;
        _hasMore = endIndex < _allImages.length;
        _isLoading = false;
      });
    } else {
      setState(() {
        _hasMore = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.cyan, fontFamily: 'Retro'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.cyan),
            onPressed: _loadInitialImages,
          ),
        ],
      ),
      body: _displayedImages.isEmpty && !_isLoading
          ? const Center(
        child: Text(
          'No items yet',
          style: TextStyle(color: Colors.white70),
        ),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              '${_allImages.length} item${_allImages.length != 1 ? 's' : ''} total',
              style: const TextStyle(
                color: Colors.cyan,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _displayedImages.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _displayedImages.length) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.cyan,
                    ),
                  );
                }

                final item = _displayedImages[index];
                return GestureDetector(
                  onTap: () => _showImageDetail(context, item),
                  child: Card(
                    color: Colors.grey[900],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                            child: Image.file(
                              File(item.imagePath),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (item.extractedText != null)
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              item.extractedText!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showImageDetail(BuildContext context, ProcessedImage item) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              backgroundColor: Colors.grey[900],
              title: const Text('Image Detail'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Image.file(
                      File(item.imagePath),
                      fit: BoxFit.contain,
                    ),
                    if (item.extractedText != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        color: Colors.grey[900],
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Extracted Text:',
                              style: TextStyle(
                                color: Colors.cyan,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SelectableText(
                              item.extractedText!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}