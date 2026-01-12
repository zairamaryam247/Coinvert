import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Firebase Service for CoinVert
/// Handles all Firestore database and Authentication operations
class FirebaseService {
  // Singleton pattern
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection references
  CollectionReference get users => _firestore.collection('users');
  CollectionReference get transactions => _firestore.collection('transactions');
  CollectionReference get transfers => _firestore.collection('transfers');
  CollectionReference get rateAlerts => _firestore.collection('rate_alerts');

  // --- Authentication Methods ---

  /// Sign Up with Email and Password
  Future<User?> signUp({required String email, required String password}) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('❌ SignUp Error: ${e.message}');
      throw e.message ?? 'Sign up failed';
    } catch (e) {
      print('❌ SignUp Error: $e');
      rethrow;
    }
  }

  /// Sign In with Email and Password
  Future<User?> signIn({required String email, required String password}) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('❌ SignIn Error: ${e.message}');
      throw e.message ?? 'Sign in failed';
    } catch (e) {
      print('❌ SignIn Error: $e');
      rethrow;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get Current User
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Stream of Auth State Changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // --- Firestore Methods ---

  /// Add a document to a collection
  Future<String> addDocument(String collection, Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      
      DocumentReference docRef = await _firestore.collection(collection).add(data);
      print('✅ Document added to $collection with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding document to $collection: $e');
      rethrow;
    }
  }

  /// Set a document with a specific ID (Useful for linking Auth UID to User Doc)
  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore.collection(collection).doc(docId).set(data);
      print('✅ Document set in $collection with ID: $docId');
    } catch (e) {
      print('❌ Error setting document in $collection: $e');
      rethrow;
    }
  }

  /// Get a document by ID
  Future<Map<String, dynamic>?> getDocument(String collection, String docId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(collection).doc(docId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('❌ Error getting document from $collection: $e');
      rethrow;
    }
  }

  /// Update a document
  Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(collection).doc(docId).update(data);
      print('✅ Document updated in $collection with ID: $docId');
    } catch (e) {
      print('❌ Error updating document in $collection: $e');
      rethrow;
    }
  }

  /// Delete a document
  Future<void> deleteDocument(String collection, String docId) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
      print('✅ Document deleted from $collection with ID: $docId');
    } catch (e) {
      print('❌ Error deleting document from $collection: $e');
      rethrow;
    }
  }

  /// Get all documents from a collection
  Future<List<Map<String, dynamic>>> getAllDocuments(String collection) async {
    try {
      QuerySnapshot querySnapshot = await _firestore.collection(collection).get();
      return querySnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              })
          .toList();
    } catch (e) {
      print('❌ Error getting all documents from $collection: $e');
      rethrow;
    }
  }

  /// Stream of documents from a collection
  Stream<List<Map<String, dynamic>>> streamCollection(String collection) {
    return _firestore.collection(collection).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => {
                    'id': doc.id,
                    ...doc.data(),
                  })
              .toList(),
        );
  }

  /// Query documents with conditions
  Future<List<Map<String, dynamic>>> queryDocuments(
    String collection, {
    String? field,
    dynamic isEqualTo,
    dynamic isGreaterThan,
    dynamic isLessThan,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      if (field != null && isEqualTo != null) {
        query = query.where(field, isEqualTo: isEqualTo);
      }
      if (field != null && isGreaterThan != null) {
        query = query.where(field, isGreaterThan: isGreaterThan);
      }
      if (field != null && isLessThan != null) {
        query = query.where(field, isLessThan: isLessThan);
      }
      if (limit != null) {
        query = query.limit(limit);
      }

      QuerySnapshot querySnapshot = await query.get();
      return querySnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              })
          .toList();
    } catch (e) {
      print('❌ Error querying documents from $collection: $e');
      rethrow;
    }
  }

  /// Check if Firebase is connected
  Future<bool> checkConnection() async {
    try {
      await _firestore.collection('_connection_test').limit(1).get();
      print('✅ Firebase connection successful');
      return true;
    } catch (e) {
      print('❌ Firebase connection failed: $e');
      return false;
    }
  }

  /// Save transaction to Firestore
  Future<String> saveTransaction(Map<String, dynamic> transaction) async {
    return await addDocument('transactions', transaction);
  }

  /// Save transfer to Firestore
  Future<String> saveTransfer(Map<String, dynamic> transfer) async {
    return await addDocument('transfers', transfer);
  }

  /// Save rate alert to Firestore
  Future<String> saveRateAlert(Map<String, dynamic> alert) async {
    return await addDocument('rate_alerts', alert);
  }

  /// Get user transactions
  Future<List<Map<String, dynamic>>> getUserTransactions(String userId) async {
    return await queryDocuments(
      'transactions',
      field: 'userId',
      isEqualTo: userId,
    );
  }

  /// Get user transfers
  Future<List<Map<String, dynamic>>> getUserTransfers(String userId) async {
    return await queryDocuments(
      'transfers',
      field: 'userId',
      isEqualTo: userId,
    );
  }
}
