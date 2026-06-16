import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// FirestoreInitService seeds ALL required collections in Firestore
/// on first app launch, so the structure is always correct.
///
/// Collections created:
/// users, customers, agents, bookings, wallet_transactions,
/// commissions, packages, hotels, buses, taxi_packages,
/// notifications, banners, leads, tickets
class FirestoreInitService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Call this on first app launch (checks if already initialized).
  static Future<void> initializeCollections() async {
    try {
      // Use a meta document to track if collections have been seeded
      final metaRef = _db.collection('_meta').doc('init');
      final metaSnap = await metaRef.get();

      if (metaSnap.exists) {
        debugPrint('[FirestoreInit] Collections already initialized.');
        return;
      }

      debugPrint('[FirestoreInit] Seeding Firestore collections...');

      final batch = _db.batch();

      // --- users ---
      final usersPlaceholder = _db.collection('users').doc('_placeholder');
      batch.set(usersPlaceholder, {
        '_placeholder': true,
        'description': 'Role-based user records. Roles: customer, agent, admin, super_admin',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- customers ---
      final customersPlaceholder = _db.collection('customers').doc('_placeholder');
      batch.set(customersPlaceholder, {
        '_placeholder': true,
        'description': 'Customer profiles with agentId link',
        'schema': {
          'uid': '',
          'fullName': '',
          'email': '',
          'mobileNumber': '',
          'profilePhoto': '',
          'dob': '',
          'gender': '',
          'pincode': '',
          'state': '',
          'city': '',
          'addressLine1': '',
          'addressLine2': '',
          'alternateMobile': '',
          'emergencyContact': '',
          'agentId': '',
          'profileCompletion': 0,
          'status': 'active',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- agents ---
      final agentsPlaceholder = _db.collection('agents').doc('_placeholder');
      batch.set(agentsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'agentId': '',
          'agencyName': '',
          'agentName': '',
          'email': '',
          'mobile': '',
          'walletBalance': 0,
          'totalCommission': 0,
          'totalBookings': 0,
          'status': 'active',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- bookings ---
      final bookingsPlaceholder = _db.collection('bookings').doc('_placeholder');
      batch.set(bookingsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'bookingId': '',
          'customerUid': '',
          'customerName': '',
          'customerMobile': '',
          'agentId': '',
          'bookingType': 'hotel | bus | taxi | package',
          'amount': 0,
          'commission': 0,
          'status': 'pending | confirmed | cancelled | completed',
          'bookingDetails': {},
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- wallet_transactions ---
      final walletPlaceholder = _db.collection('wallet_transactions').doc('_placeholder');
      batch.set(walletPlaceholder, {
        '_placeholder': true,
        'schema': {
          'transactionId': '',
          'userId': '',
          'amount': 0,
          'type': 'credit | debit | refund',
          'openingBalance': 0,
          'closingBalance': 0,
          'description': '',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- commissions ---
      final commissionsPlaceholder = _db.collection('commissions').doc('_placeholder');
      batch.set(commissionsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'commissionId': '',
          'bookingId': '',
          'agentId': '',
          'commissionAmount': 0,
          'status': 'pending | paid',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- packages ---
      final packagesPlaceholder = _db.collection('packages').doc('_placeholder');
      batch.set(packagesPlaceholder, {
        '_placeholder': true,
        'schema': {
          'packageId': '',
          'title': '',
          'destination': '',
          'price': 0,
          'days': 0,
          'nights': 0,
          'images': [],
          'inclusions': [],
          'exclusions': [],
          'isActive': true,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- hotels ---
      final hotelsPlaceholder = _db.collection('hotels').doc('_placeholder');
      batch.set(hotelsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'hotelId': '',
          'name': '',
          'location': '',
          'city': '',
          'state': '',
          'rating': 0,
          'price': 0,
          'images': [],
          'amenities': [],
          'isActive': true,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- buses ---
      final busesPlaceholder = _db.collection('buses').doc('_placeholder');
      batch.set(busesPlaceholder, {
        '_placeholder': true,
        'schema': {
          'busId': '',
          'operator': '',
          'type': '',
          'from': '',
          'to': '',
          'departure': '',
          'arrival': '',
          'price': 0,
          'seats': 0,
          'isActive': true,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- taxi_packages ---
      final taxiPlaceholder = _db.collection('taxi_packages').doc('_placeholder');
      batch.set(taxiPlaceholder, {
        '_placeholder': true,
        'schema': {
          'taxiId': '',
          'vehicleType': '',
          'capacity': 0,
          'pricePerKm': 0,
          'basePrice': 0,
          'isActive': true,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- notifications ---
      final notificationsPlaceholder = _db.collection('notifications').doc('_placeholder');
      batch.set(notificationsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'notificationId': '',
          'userId': '',
          'title': '',
          'message': '',
          'type': 'booking | offer | system',
          'isRead': false,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- banners ---
      final bannersPlaceholder = _db.collection('banners').doc('_placeholder');
      batch.set(bannersPlaceholder, {
        '_placeholder': true,
        'schema': {
          'bannerId': '',
          'imageUrl': '',
          'targetUrl': '',
          'title': '',
          'isActive': true,
          'order': 0,
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- leads ---
      final leadsPlaceholder = _db.collection('leads').doc('_placeholder');
      batch.set(leadsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'leadId': '',
          'name': '',
          'mobile': '',
          'destination': '',
          'assignedAgentId': '',
          'status': 'new | contacted | converted | lost',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- tickets ---
      final ticketsPlaceholder = _db.collection('tickets').doc('_placeholder');
      batch.set(ticketsPlaceholder, {
        '_placeholder': true,
        'schema': {
          'ticketId': '',
          'customerUid': '',
          'subject': '',
          'message': '',
          'status': 'open | in_progress | resolved | closed',
          'createdAt': null,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --- commission_settings ---
      final commissionSettings = _db.collection('commission_settings').doc('default');
      batch.set(commissionSettings, {
        'hotel': 10.0,   // 10%
        'bus': 5.0,      // 5%
        'taxi': 8.0,     // 8%
        'package': 12.0, // 12%
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      // Mark as initialized
      await metaRef.set({
        'initialized': true,
        'version': '1.0.0',
        'collectionsCreated': [
          'users', 'customers', 'agents', 'bookings',
          'wallet_transactions', 'commissions', 'packages',
          'hotels', 'buses', 'taxi_packages', 'notifications',
          'banners', 'leads', 'tickets', 'commission_settings',
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('[FirestoreInit] ✅ All 15 collections seeded successfully!');
    } catch (e) {
      debugPrint('[FirestoreInit] ❌ Error seeding collections: $e');
    }
  }
}
