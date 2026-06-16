import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_booking_app/core/models/agent_model.dart';
import 'package:travel_booking_app/core/models/booking_model.dart';
import 'package:travel_booking_app/core/models/user_model.dart';
import 'package:travel_booking_app/core/providers/auth_provider.dart';

final agentsProvider = StreamProvider<List<AgentModel>>((ref) {
  return FirebaseFirestore.instance.collection('agents').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => AgentModel.fromJson(doc.data())).toList();
  });
});

final currentAgentProvider = StreamProvider<AgentModel?>((ref) {
  final userDoc = ref.watch(currentUserDocProvider).value;
  if (userDoc == null || userDoc['role'] != 'agent') return Stream.value(null);

  return FirebaseFirestore.instance.collection('agents').doc(userDoc['uid']).snapshots().map((doc) {
    if (doc.exists && doc.data() != null) {
      return AgentModel.fromJson(doc.data()!);
    }
    return null;
  });
});

final allUsersProvider = StreamProvider<List<UserModel>>((ref) {
  return FirebaseFirestore.instance.collection('users').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
  });
});

final agentCustomersProvider = StreamProvider<List<UserModel>>((ref) {
  final agent = ref.watch(currentAgentProvider).value;
  if (agent == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .where('role', isEqualTo: 'customer')
      .where('agentId', isEqualTo: agent.agentId)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
  });
});

final allBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  return FirebaseFirestore.instance.collection('bookings').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList();
  });
});

final agentBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final agent = ref.watch(currentAgentProvider).value;
  if (agent == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('bookings')
      .where('agentId', isEqualTo: agent.agentId)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) => BookingModel.fromJson(doc.data())).toList();
  });
});
