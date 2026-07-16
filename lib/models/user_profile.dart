class UserProfile {
  final String uid;
  final String email;
  final String fullName;
  final String phone;
  final String? photoUrl;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phone,
    this.photoUrl,
  });

  bool get isComplete => fullName.trim().isNotEmpty && phone.trim().isNotEmpty;

  UserProfile copyWith({String? fullName, String? phone}) {
    return UserProfile(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      photoUrl: photoUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'fullName': fullName,
        'phone': phone,
        'photoUrl': photoUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['uid'] as String? ?? '',
        email: json['email'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
      );
}
