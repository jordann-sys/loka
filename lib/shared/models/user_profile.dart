/// Represents an authenticated LOKA user profile.
///
/// Maps directly to the Firestore `users` schema planned for Phase 2.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.lokaId,
    required this.email,
    required this.username,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
    this.sharingEnabled = true,
    this.ghostMode = false,
  });

  final String uid;
  final String lokaId;
  final String email;
  final String username;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final bool sharingEnabled;
  final bool ghostMode;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return username.isNotEmpty ? username[0].toUpperCase() : 'L';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? uid,
    String? lokaId,
    String? email,
    String? username,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    bool? sharingEnabled,
    bool? ghostMode,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      lokaId: lokaId ?? this.lokaId,
      email: email ?? this.email,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      sharingEnabled: sharingEnabled ?? this.sharingEnabled,
      ghostMode: ghostMode ?? this.ghostMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'lokaId': lokaId,
      'email': email,
      'username': username,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'sharingEnabled': sharingEnabled,
      'ghostMode': ghostMode,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String,
      lokaId: json['lokaId'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      photoUrl: json['photoUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      sharingEnabled: json['sharingEnabled'] as bool? ?? true,
      ghostMode: json['ghostMode'] as bool? ?? false,
    );
  }
}
