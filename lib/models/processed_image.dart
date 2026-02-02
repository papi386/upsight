enum TreatmentType { enhanced, text, original, background }

class ProcessedImage {
  final int? id; // ← nullable
  final String imagePath;
  final String? extractedText;
  final TreatmentType type;
  final DateTime processedAt;

  ProcessedImage({
    this.id, // ← optional
    required this.imagePath,
    this.extractedText,
    required this.type,
    required this.processedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id, // will be null on insert
      'imagePath': imagePath,
      'extractedText': extractedText,
      'type': type.index,
      'processedAt': processedAt.millisecondsSinceEpoch,
    };
  }

  factory ProcessedImage.fromMap(Map<String, dynamic> map) {
    return ProcessedImage(
      id: map['id'] as int?,
      imagePath: map['imagePath'] as String,
      extractedText: map['extractedText'] as String?,
      type: TreatmentType.values[map['type'] as int],
      processedAt:
          DateTime.fromMillisecondsSinceEpoch(map['processedAt'] as int),
    );
  }
}
