import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_booking_app/features/profile/data/models/customer_model.dart';

final customerProvider = StreamProvider<CustomerModel?>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  
  if (user == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('customers')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) {
        if (snapshot.exists && snapshot.data() != null) {
          return CustomerModel.fromJson(snapshot.data()!);
        } else {
          // If document doesn't exist yet (e.g. just signed up), return a default model with uid
          return CustomerModel(
            uid: user.uid,
            email: user.email ?? '',
            fullName: user.displayName ?? '',
          );
        }
      });
});

/// Utility to save the profile to Firestore and recalculate completion percentage
Future<void> updateCustomerProfile(CustomerModel updatedCustomer) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw Exception('No authenticated user');

  final firestore = FirebaseFirestore.instance;
  final docRef = firestore.collection('customers').doc(user.uid);

  // Recalculate completion score before saving
  final newScore = updatedCustomer.calculateProfileCompletion;
  final finalModel = updatedCustomer.copyWith(profileCompletion: newScore);

  await docRef.set(finalModel.toJson(), SetOptions(merge: true));
}
