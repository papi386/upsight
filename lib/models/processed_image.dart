/// Enum used across the app to tag what kind of processing was done.
/// The .index values are what get stored in the DB (0, 1, 2, 3).
enum TreatmentType {
  text,        // 0 — OCR / text extraction
  enhanced,    // 1 — image enhancement
  background,  // 2 — background removal
  original,    // 3 — used as a filter meaning "show all"
}

class ProcessedImage {
  final int? id; // null before first insert, set by AUTOINCREMENT after
  final String imagePath;
  final String? extractedText;
  final int type; // integer enum — matches TreatmentType.index
  final int processedAt; // epoch ms

  ProcessedImage({
    this.id,
    required this.imagePath,
    this.extractedText,
    required this.type,
    required this.processedAt,
  });

  factory ProcessedImage.fromMap(Map<String, dynamic> map) {
    return ProcessedImage(
      id: map['id'] as int?,
      imagePath: map['imagePath'] as String,
      extractedText: map['extractedText'] as String?,
      type: map['type'] as int,
      processedAt: map['processedAt'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'imagePath': imagePath,
      'extractedText': extractedText,
      'type': type,
      'processedAt': processedAt,
    };
    // Don't include id if it's null — let AUTOINCREMENT handle it
    if (id != null) map['id'] = id;
    return map;
  }
}