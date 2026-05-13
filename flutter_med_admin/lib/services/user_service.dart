import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUser({
    required String uid,
    required String email,
    required String username,
    required String role,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'email': email,
      'username': username,
      'role': role,
      'createdAt': Timestamp.now(),
    });
  }

  Future<Map<String, dynamic>> getUser(String uid) async {
    final doc =
        await _firestore.collection('users').doc(uid).get();
    return doc.data()!;
  }
}
