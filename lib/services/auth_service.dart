import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._init();
  
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  AuthService._init();

  factory AuthService() {
    return _instance;
  }

  /// Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Get current user
  User? getCurrentUser() {
    return _firebaseAuth.currentUser;
  }

  /// Sign up with email and create user profile
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String flatNo,
    required String role,
  }) async {
    try {
      // Create user in Firebase Auth
      UserCredential userCredential = await _firebaseService.signUp(email, password);
      User? user = userCredential.user;

      if (user != null) {
        // Create user document in Firestore
        await _firebaseService.createUser(
          uid: user.uid,
          name: name,
          email: email,
          phone: phone,
          role: role,
          flatNo: flatNo,
        );

        // Set display name
        await user.updateDisplayName(name);

        return user;
      }
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
    return null;
  }

  /// Sign in with email and password
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _firebaseService.signIn(email, password);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _firebaseService.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? flatNo,
  }) async {
    try {
      Map<String, dynamic> updateData = {};
      
      if (name != null) {
        updateData['name'] = name;
        await _firebaseAuth.currentUser?.updateDisplayName(name);
      }
      if (phone != null) updateData['phone'] = phone;
      if (flatNo != null) updateData['flat_no'] = flatNo;

      if (updateData.isNotEmpty) {
        await _firebaseService.updateUser(uid, updateData);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _firebaseService.getUser(uid);
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  /// Check if email already exists
  Future<bool> doesEmailExist(String email) async {
    try {
      final methods = await _firebaseAuth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-email') {
        return false;
      }
      rethrow;
    }
  }

  /// Verify email
  Future<void> sendEmailVerification() async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword(String newPassword) async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.updatePassword(newPassword);
      }
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  /// Delete account
  Future<void> deleteAccount() async {
    try {
      User? user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.delete();
      }
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }
}
