class UserModel {
  final int id;
  final String name;
  final String email;
  final String? googleId;
  final String? avatar;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.googleId,
    this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      googleId: json['google_id'] as String?,
      avatar: json['avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'google_id': googleId,
      'avatar': avatar,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? googleId,
    String? avatar,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      googleId: googleId ?? this.googleId,
      avatar: avatar ?? this.avatar,
    );
  }
}
