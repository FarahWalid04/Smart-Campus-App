import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Create a profile when a user registers.
  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    String photoUrl = '',
  }) async {
    await firestore.collection('users').doc(uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'photoUrl': photoUrl.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Listen for changes to the user's profile.
  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserProfileStream(
    String uid,
  ) {
    return firestore.collection('users').doc(uid).snapshots();
  }

  // Update the editable profile fields.
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String photoUrl,
  }) async {
    await firestore.collection('users').doc(uid).update({
      'name': name.trim(),
      'photoUrl': photoUrl.trim(),
    });
  }
}
