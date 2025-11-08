  class Profile {
    final String id;
    final String email;
    final String? username;
    final DateTime createdAt;

    Profile({
      required this.id,
      required this.email,
      this.username,
      required this.createdAt,
    });

    factory Profile.fromJson(Map<String, dynamic> json) {
      return Profile(
        id: json['id'] as String,
        email: json['email'] as String,
        username: json['username'] as String?,
        createdAt: DateTime.parse(json['created_at']),
      );
    }

    Profile copyWith({
      String? id,
      String? email,
      String? username,
      DateTime? createdAt,
    }) {
      return Profile(
        id: id ?? this.id,
        email: email ?? this.email,
        username: username ?? this.username,
        createdAt: createdAt ?? this.createdAt,
      );
    }
  }
