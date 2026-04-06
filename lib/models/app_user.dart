class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String passwordHash; // stored as simple hash for local storage

  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'passwordHash': passwordHash,
      };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] ?? '',
        fullName: map['fullName'] ?? '',
        email: map['email'] ?? '',
        passwordHash: map['passwordHash'] ?? '',
      );

  AppUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? passwordHash,
  }) =>
      AppUser(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
      );
}
