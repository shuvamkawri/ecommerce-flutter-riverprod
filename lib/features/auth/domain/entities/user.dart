class User {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? token;
  final String? refreshToken;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.token,
    this.refreshToken,
  });

  String get fullName => '$firstName $lastName';

  User copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? token,
    String? refreshToken,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }
}
