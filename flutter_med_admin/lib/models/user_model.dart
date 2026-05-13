class AppUser {
  final String uid;
  final String email;
  final String username;
  final String role;

  AppUser({
    required this.uid,
    required this.email,
    required this.username,
    required this.role,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      email: data['email'],
      username: data['username'],
      role: data['role'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'role': role,
    };
  }
}
