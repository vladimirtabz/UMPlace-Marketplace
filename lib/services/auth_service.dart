import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Admin Email Configuration
  static const String adminEmail = 'v.tabudlong.529860@umindanao.edu.ph';
  static const String requiredDomain = '@umindanao.edu.ph';

  // Check if current user is admin
  bool get isAdmin {
    return _auth.currentUser?.email == adminEmail;
  }

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign In with Google
  Future<UserCredential?> signInWithGoogle() => _signInWithGoogle();

  // Sign Out - fully clears the session so a different account can be used
  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }

  // Sign In with Google (forces account picker every time)
  Future<UserCredential?> signInWithGoogleFresh() =>
      _signInWithGoogle(forceAccountPicker: true);

  Future<UserCredential?> _signInWithGoogle({
    bool forceAccountPicker = false,
  }) async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // Web: Use Firebase Auth signInWithPopup directly
        final googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        googleProvider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        // Mobile: Use Google Sign-In package (Credential Manager API)
        if (forceAccountPicker) {
          await _googleSignIn.signOut();
        }
        final googleUser = await _googleSignIn.authenticate();

        final googleAuth = googleUser.authentication;
        final OAuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
      }

      // Check the email domain
      final email = userCredential.user?.email ?? '';
      if (!email.endsWith(requiredDomain)) {
        // Sign out if the domain is incorrect
        await signOut();
        throw Exception(
          'Access Denied. You must use a $requiredDomain email address.',
        );
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow;
    } on GoogleSignInException catch (e) {
      final desc = e.description ?? '';
      // Android Credential Manager surfaces GMS OAuth rejection ([16] Account reauth failed)
      // as GetCredentialCancellationException rather than a user-initiated cancel.
      if (e.code == GoogleSignInExceptionCode.canceled &&
          !desc.contains('[16]') &&
          !desc.toLowerCase().contains('reauth')) {
        return null;
      }
      if (desc.contains('[16]') || desc.toLowerCase().contains('reauth')) {
        throw Exception(
          'Google Sign-In configuration error (code 16: Account reauth failed). '
          'Verify this build\'s SHA-1 fingerprint is registered in Firebase Console.',
        );
      }
      rethrow;
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('popup-closed-by-user') ||
          errorStr.contains('cancelled-popup-request') ||
          errorStr.contains('sign_in_canceled') ||
          errorStr.contains('12501')) {
        return null;
      }
      rethrow;
    }
  }

  // User Data Management
  Future<UserModel?> getUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      // Initialize user data if not exists
      final newUser = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? user.email?.split('@')[0] ?? 'User',
      );
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(newUser.toFirestore());
      return newUser;
    }
    return UserModel.fromFirestore(doc);
  }

  Future<void> completeOnboarding() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('users').doc(user.uid).update({
      'hasCompletedOnboarding': true,
    });
  }

  Future<void> toggleSavedItem(String listingId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    final docRef = _firestore.collection('users').doc(user.uid);
    
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      
      final data = snapshot.data() as Map<String, dynamic>;
      List<String> saved = List<String>.from(data['savedItems'] ?? []);
      
      if (saved.contains(listingId)) {
        saved.remove(listingId);
      } else {
        saved.add(listingId);
      }
      
      transaction.update(docRef, {'savedItems': saved});
    });
  }

  Future<void> updateProfile(String newName, {String? profileImageUrl}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    
    // Update Firebase Auth profile
    await user.updateDisplayName(newName);
    if (profileImageUrl != null) {
      await user.updatePhotoURL(profileImageUrl);
    }
    
    // Update Firestore user document
    final updateData = <String, dynamic>{'displayName': newName};
    if (profileImageUrl != null) {
      updateData['profileImageUrl'] = profileImageUrl;
    }
    
    await _firestore.collection('users').doc(user.uid).update(updateData);
  }

  /// Updates the user's payout e-wallet numbers for receiving escrow earnings.
  Future<void> updatePaymentMethods({String? gcash, String? maya}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final methods = <String, String>{};
    if (gcash != null && gcash.trim().isNotEmpty) {
      methods['gcash'] = gcash.trim();
    }
    if (maya != null && maya.trim().isNotEmpty) {
      methods['maya'] = maya.trim();
    }

    await _firestore.collection('users').doc(user.uid).update({
      'paymentMethods': methods,
    });
  }

  Future<void> verifyId(String idUrl) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'verificationStatus': 'pending',
      'studentIdUrl': idUrl,
    });
  }

  Future<void> approveVerification(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return;

    final userData = UserModel.fromFirestore(doc);
    int newScore = userData.trustScore + 20;
    if (newScore > 100) newScore = 100;

    await _firestore.collection('users').doc(uid).update({
      'verificationStatus': 'verified',
      'trustScore': newScore,
    });
  }

  Future<void> rejectVerification(String uid) async {
    await _firestore.collection('users').doc(uid).update({
      'verificationStatus': 'rejected',
    });
  }

  Stream<UserModel?> get userModelStream async* {
    await for (final user in _auth.authStateChanges()) {
      if (user == null) {
        yield null;
      } else {
        yield* _firestore
            .collection('users')
            .doc(user.uid)
            .snapshots()
            .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
      }
    }
  }
}
