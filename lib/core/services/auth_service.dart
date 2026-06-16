import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:travel_booking_app/core/constants/app_constants.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Returns the current logged-in user, or null if guest.
  static User? get currentUser => _auth.currentUser;

  /// Returns true if a user is logged in.
  static bool get isLoggedIn => _auth.currentUser != null;

  /// Stream of auth state changes.
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Stream of token changes (useful for session expiry or token invalidation)
  static Stream<User?> get idTokenChanges => _auth.idTokenChanges();

  /// Sign in with Google and create/merge Firestore documents
  static Future<UserCredential?> signInWithGoogle({String expectedRole = 'customer'}) async {
    UserCredential userCredential;
    
    if (kIsWeb) {
      // Flutter Web: use signInWithPopup
      GoogleAuthProvider authProvider = GoogleAuthProvider();
      userCredential = await _auth.signInWithPopup(authProvider);
    } else {
      // Trigger the Google account picker for Mobile
      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance.authenticate();
      if (googleUser == null) return null; // User cancelled

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      userCredential = await _auth.signInWithCredential(credential);
    }

    final User? user = userCredential.user;

    if (user != null) {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snap = await userRef.get();
      if (!snap.exists) {
        if (expectedRole == 'agent') {
          await createAgentDocument(
            user.uid,
            user.displayName ?? 'Partner',
            user.email ?? '',
            '', // agencyName
            '', // mobile
            '', // state
            '', // city
            '', // pincode
          );
        } else {
          await createCustomerDocument(
            user.uid,
            user.displayName ?? 'User',
            user.email ?? '',
            '', // mobile
          );
        }
      }
    }

    return userCredential;
  }

  /// Sign out and clear session.
  static Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {} // ignore if Google sign-in was not used
    await _auth.signOut();
    // Reset onboarding state so user sees onboarding after explicit logout
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingCompleteKey, false);
  }

  /// Sign up with email and password
  static Future<UserCredential?> signUpWithEmail(String email, String password, String name, String mobile) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
      // Create Firestore customer document immediately after signup
      if (credential.user != null) {
        await createCustomerDocument(credential.user!.uid, name, email, mobile);
      }
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign up partner with email and password
  static Future<UserCredential?> signUpPartner({
    required String email,
    required String password,
    required String partnerName,
    required String agencyName,
    required String mobileNumber,
    required String state,
    required String city,
    required String pincode,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(partnerName);
      if (credential.user != null) {
        await createAgentDocument(credential.user!.uid, partnerName, email, agencyName, mobileNumber, state, city, pincode);
      }
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  /// Creates both users and customers documents on signup
  static Future<void> createCustomerDocument(String uid, String name, String email, String mobile) async {
    final firestore = FirebaseFirestore.instance;
    final userRef = firestore.collection('users').doc(uid);
    final customerRef = firestore.collection('customers').doc(uid);
    final walletRef = firestore.collection('wallets').doc(uid);
    
    final snap = await userRef.get();
    if (!snap.exists) {
      final batch = firestore.batch();
      
      // Create root users document for role hierarchy
      batch.set(userRef, {
        'uid': uid,
        'role': 'customer',
        'fullName': name,
        'email': email,
        'mobile': mobile,
        'profilePhoto': '',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create detailed customers document
      batch.set(customerRef, {
        'uid': uid,
        'fullName': name,
        'email': email,
        'mobileNumber': mobile,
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
        'agentId': 'AGT001', // Default required agent
        'role': 'customer',
        'status': 'active',
        'profileCompletion': 20, // name + email = 20%
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create empty wallet
      batch.set(walletRef, {
        'uid': uid,
        'balance': 0.0,
        'currency': 'INR',
        'status': 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      await batch.commit();
    }
  }

  /// Creates agent document
  static Future<void> createAgentDocument(String uid, String name, String email, String agencyName, String mobile, String state, String city, String pincode) async {
    final firestore = FirebaseFirestore.instance;
    final userRef = firestore.collection('users').doc(uid);
    final agentRef = firestore.collection('agents').doc(uid);
    final walletRef = firestore.collection('wallets').doc(uid);
    
    final snap = await userRef.get();
    if (!snap.exists) {
      final batch = firestore.batch();
      
      batch.set(userRef, {
        'uid': uid,
        'role': 'agent',
        'fullName': name,
        'email': email,
        'mobile': mobile,
        'profilePhoto': '',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.set(agentRef, {
        'uid': uid,
        'agencyName': agencyName,
        'partnerName': name,
        'email': email,
        'mobileNumber': mobile,
        'state': state,
        'city': city,
        'pincode': pincode,
        'role': 'agent',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      batch.set(walletRef, {
        'uid': uid,
        'balance': 0.0,
        'currency': 'INR',
        'status': 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      await batch.commit();
    }
  }

  /// Log in with email and password
  static Future<UserCredential?> loginWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Send password reset email
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }
}

