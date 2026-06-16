import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Stream of Firebase Auth User
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Stream of custom User Document from Firestore
final currentUserDocProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(authStateProvider).value;
  
  if (user == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) => snapshot.data());
});

// Provider for specific User Role ('customer', 'agent', 'admin', 'super_admin')
final userRoleProvider = Provider<String?>((ref) {
  final doc = ref.watch(currentUserDocProvider).value;
  if (doc == null) return null;
  return doc['role'] as String?;
});
