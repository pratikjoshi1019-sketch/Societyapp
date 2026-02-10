import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._init();
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirebaseService._init();

  factory FirebaseService() {
    return _instance;
  }

  // Collections
  static const String usersCollection = 'users';
  static const String homesCollection = 'homes';
  static const String maintenanceCollection = 'maintenance';
  static const String eventsCollection = 'events';
  static const String noticesCollection = 'notices';
  static const String staffCollection = 'staff';
  static const String visitorsCollection = 'visitors';
  static const String documentsCollection = 'documents';
  static const String householdCollection = 'household';

  // ==================== AUTH METHODS ====================
  
  /// Sign up with email and password
  Future<UserCredential> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Sign in with email and password
  Future<UserCredential> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Handle auth errors
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'The account already exists for this email.';
      default:
        return e.message ?? 'An unknown error occurred';
    }
  }

  // ==================== USERS METHODS ====================

  /// Create a new user document
  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String role,
    required String flatNo,
  }) async {
    try {
      await _firestore.collection(usersCollection).doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role, // admin, resident, security
        'flat_no': flatNo,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error creating user: $e';
    }
  }

  /// Get user data
  Future<DocumentSnapshot> getUser(String uid) async {
    try {
      return await _firestore.collection(usersCollection).doc(uid).get();
    } catch (e) {
      throw 'Error fetching user: $e';
    }
  }

  /// Update user data
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(usersCollection).doc(uid).update({
        ...data,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error updating user: $e';
    }
  }

  /// Get all users
  Future<QuerySnapshot> getAllUsers() async {
    try {
      return await _firestore.collection(usersCollection).get();
    } catch (e) {
      throw 'Error fetching users: $e';
    }
  }

  // ==================== HOMES METHODS ====================

  /// Add a home
  Future<String> addHome({
    required String flatNo,
    required String block,
    required String ownerId,
    required bool isOccupied,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(homesCollection).add({
        'flat_no': flatNo,
        'block': block,
        'owner_id': ownerId,
        'is_occupied': isOccupied,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding home: $e';
    }
  }

  /// Get all homes
  Future<QuerySnapshot> getAllHomes() async {
    try {
      return await _firestore.collection(homesCollection).get();
    } catch (e) {
      throw 'Error fetching homes: $e';
    }
  }

  /// Update home
  Future<void> updateHome(String homeId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(homesCollection).doc(homeId).update(data);
    } catch (e) {
      throw 'Error updating home: $e';
    }
  }

  // ==================== MAINTENANCE METHODS ====================

  /// Add maintenance record
  Future<String> addMaintenance({
    required String title,
    required String description,
    required double amount,
    required String dueDate,
    required String status,
    required String userId,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(maintenanceCollection).add({
        'title': title,
        'description': description,
        'amount': amount,
        'due_date': dueDate,
        'status': status, // pending, paid
        'user_id': userId,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding maintenance: $e';
    }
  }

  /// Get all maintenance records
  Future<QuerySnapshot> getAllMaintenance() async {
    try {
      return await _firestore.collection(maintenanceCollection).get();
    } catch (e) {
      throw 'Error fetching maintenance: $e';
    }
  }

  /// Update maintenance
  Future<void> updateMaintenance(String maintenanceId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(maintenanceCollection).doc(maintenanceId).update(data);
    } catch (e) {
      throw 'Error updating maintenance: $e';
    }
  }

  // ==================== EVENTS METHODS ====================

  /// Add event
  Future<String> addEvent({
    required String title,
    required String description,
    required String date,
    required String location,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(eventsCollection).add({
        'title': title,
        'description': description,
        'date': date,
        'location': location,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding event: $e';
    }
  }

  /// Get all events
  Future<QuerySnapshot> getAllEvents() async {
    try {
      return await _firestore
          .collection(eventsCollection)
          .orderBy('date', descending: true)
          .get();
    } catch (e) {
      throw 'Error fetching events: $e';
    }
  }

  /// Update event
  Future<void> updateEvent(String eventId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(eventsCollection).doc(eventId).update(data);
    } catch (e) {
      throw 'Error updating event: $e';
    }
  }

  /// Delete event
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection(eventsCollection).doc(eventId).delete();
    } catch (e) {
      throw 'Error deleting event: $e';
    }
  }

  // ==================== NOTICES METHODS ====================

  /// Add notice
  Future<String> addNotice({
    required String title,
    required String content,
    required String date,
    required String priority,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(noticesCollection).add({
        'title': title,
        'content': content,
        'date': date,
        'priority': priority,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding notice: $e';
    }
  }

  /// Get all notices
  Future<QuerySnapshot> getAllNotices() async {
    try {
      return await _firestore
          .collection(noticesCollection)
          .orderBy('date', descending: true)
          .get();
    } catch (e) {
      throw 'Error fetching notices: $e';
    }
  }

  /// Update notice
  Future<void> updateNotice(String noticeId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(noticesCollection).doc(noticeId).update(data);
    } catch (e) {
      throw 'Error updating notice: $e';
    }
  }

  /// Delete notice
  Future<void> deleteNotice(String noticeId) async {
    try {
      await _firestore.collection(noticesCollection).doc(noticeId).delete();
    } catch (e) {
      throw 'Error deleting notice: $e';
    }
  }

  // ==================== STAFF METHODS ====================

  /// Add staff member
  Future<String> addStaff({
    required String name,
    required String role,
    required String phone,
    required bool isInside,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(staffCollection).add({
        'name': name,
        'role': role,
        'phone': phone,
        'is_inside': isInside,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding staff: $e';
    }
  }

  /// Get all staff
  Future<QuerySnapshot> getAllStaff() async {
    try {
      return await _firestore.collection(staffCollection).get();
    } catch (e) {
      throw 'Error fetching staff: $e';
    }
  }

  /// Update staff
  Future<void> updateStaff(String staffId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(staffCollection).doc(staffId).update(data);
    } catch (e) {
      throw 'Error updating staff: $e';
    }
  }

  /// Delete staff
  Future<void> deleteStaff(String staffId) async {
    try {
      await _firestore.collection(staffCollection).doc(staffId).delete();
    } catch (e) {
      throw 'Error deleting staff: $e';
    }
  }

  // ==================== VISITORS METHODS ====================

  /// Add visitor
  Future<String> addVisitor({
    required String name,
    required String purpose,
    required String dateTime,
    required String flatNo,
    required String status,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(visitorsCollection).add({
        'name': name,
        'purpose': purpose,
        'date_time': dateTime,
        'flat_no': flatNo,
        'status': status, // pending, approved, rejected
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding visitor: $e';
    }
  }

  /// Get all visitors
  Future<QuerySnapshot> getAllVisitors() async {
    try {
      return await _firestore
          .collection(visitorsCollection)
          .orderBy('date_time', descending: true)
          .get();
    } catch (e) {
      throw 'Error fetching visitors: $e';
    }
  }

  /// Update visitor
  Future<void> updateVisitor(String visitorId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(visitorsCollection).doc(visitorId).update(data);
    } catch (e) {
      throw 'Error updating visitor: $e';
    }
  }

  // ==================== DOCUMENTS METHODS ====================

  /// Add document
  Future<String> addDocument({
    required String name,
    required String category,
    required String url,
    required String uploadedBy,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(documentsCollection).add({
        'name': name,
        'category': category,
        'url': url,
        'uploaded_by': uploadedBy,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding document: $e';
    }
  }

  /// Get all documents
  Future<QuerySnapshot> getAllDocuments() async {
    try {
      return await _firestore.collection(documentsCollection).get();
    } catch (e) {
      throw 'Error fetching documents: $e';
    }
  }

  /// Delete document
  Future<void> deleteDocument(String docId) async {
    try {
      await _firestore.collection(documentsCollection).doc(docId).delete();
    } catch (e) {
      throw 'Error deleting document: $e';
    }
  }

  // ==================== HOUSEHOLD METHODS ====================

  /// Add household member
  Future<String> addHouseholdMember({
    required String userId,
    required String name,
    required String relationship,
    required int age,
  }) async {
    try {
      DocumentReference docRef = await _firestore.collection(householdCollection).add({
        'user_id': userId,
        'name': name,
        'relationship': relationship,
        'age': age,
        'created_at': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw 'Error adding household member: $e';
    }
  }

  /// Get household members for a user
  Future<QuerySnapshot> getHouseholdMembers(String userId) async {
    try {
      return await _firestore
          .collection(householdCollection)
          .where('user_id', isEqualTo: userId)
          .get();
    } catch (e) {
      throw 'Error fetching household members: $e';
    }
  }

  /// Update household member
  Future<void> updateHouseholdMember(String memberId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(householdCollection).doc(memberId).update(data);
    } catch (e) {
      throw 'Error updating household member: $e';
    }
  }

  /// Delete household member
  Future<void> deleteHouseholdMember(String memberId) async {
    try {
      await _firestore.collection(householdCollection).doc(memberId).delete();
    } catch (e) {
      throw 'Error deleting household member: $e';
    }
  }

  // ==================== REAL-TIME LISTENERS ====================

  /// Listen to events in real-time
  Stream<QuerySnapshot> listenToEvents() {
    return _firestore
        .collection(eventsCollection)
        .orderBy('date', descending: true)
        .snapshots();
  }

  /// Listen to notices in real-time
  Stream<QuerySnapshot> listenToNotices() {
    return _firestore
        .collection(noticesCollection)
        .orderBy('date', descending: true)
        .snapshots();
  }

  /// Listen to maintenance in real-time
  Stream<QuerySnapshot> listenToMaintenance() {
    return _firestore
        .collection(maintenanceCollection)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  /// Listen to visitors in real-time
  Stream<QuerySnapshot> listenToVisitors() {
    return _firestore
        .collection(visitorsCollection)
        .orderBy('date_time', descending: true)
        .snapshots();
  }
}
