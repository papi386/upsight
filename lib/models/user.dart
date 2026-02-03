class User {
  final String id;
  final String? email;
  final String? username;       // ← NEW
  final String? faceSignature;
  final String? avatarPath;     // ← NEW  local file path to chosen avatar image
  final DateTime createdAt;

  User({
    required this.id,
    this.email,
    this.username,
    this.faceSignature,
    this.avatarPath,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id:             map['id'] as String,
      email:          map['email'] as String?,
      username:       map['username'] as String?,
      faceSignature:  map['face_signature'] as String?,
      avatarPath:     map['avatar_path'] as String?,
      createdAt:      DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':               id,
      'email':            email,
      'username':         username,
      'face_signature':   faceSignature,
      'avatar_path':      avatarPath,
      'created_at':       createdAt.millisecondsSinceEpoch,
    };
  }
}