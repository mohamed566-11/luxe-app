class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String? coverUrl;
  final String role;
  final List<Map<String, dynamic>> addresses;
  final List<Map<String, dynamic>> paymentMethods;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
    this.coverUrl,
    this.addresses = const [],
    this.paymentMethods = const [],
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String?,
      photoUrl: data['photoUrl'] as String?,
      coverUrl: data['coverUrl'] as String?,
      role: data['role'] as String? ?? 'customer',
      addresses: List<Map<String, dynamic>>.from(data['addresses'] ?? []),
      paymentMethods: List<Map<String, dynamic>>.from(data['paymentMethods'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (coverUrl != null) 'coverUrl': coverUrl,
      'role': role,
      'addresses': addresses,
      'paymentMethods': paymentMethods,
    };
  }
}
