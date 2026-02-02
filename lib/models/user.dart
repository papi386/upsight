class User {
  final String id;
  final String? email;
  final String? faceSignature;
  final DateTime createdAt;

  User(
      {required this.id,
      this.email,
      this.faceSignature,
      required this.createdAt});

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'faceSignature': faceSignature,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  static User fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        email: json['email'] as String?,
        faceSignature: json['faceSignature'] as String?,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      );
}
