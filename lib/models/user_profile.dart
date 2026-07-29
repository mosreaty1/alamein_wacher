class UserProfile {
  final String uid;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final String city;
  final String? photoUrl;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.phone,
    this.address = '',
    this.city = '',
    this.photoUrl,
  });

  bool get isComplete => fullName.trim().isNotEmpty && phone.trim().isNotEmpty;

  UserProfile copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? city,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      photoUrl: photoUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'city': city,
        'photoUrl': photoUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['uid'] as String? ?? '',
        email: json['email'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        city: json['city'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
      );
}
