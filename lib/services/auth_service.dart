import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../config/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Stream<UserModel?> get currentUserData {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final doc =
          await _firestore.collection(AppConstants.collectionUsers).doc(user.uid).get();
      if (!doc.exists) return null;
      return UserModel.fromMap(user.uid, doc.data()!);
    });
  }

  Future<UserModel> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No authenticated user');
    final doc =
        await _firestore.collection(AppConstants.collectionUsers).doc(user.uid).get();
    if (!doc.exists) throw Exception('User data not found');
    return UserModel.fromMap(user.uid, doc.data()!);
  }

  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
    required String phone,
    required String address,
  }) async {
    final userCred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final userModel = UserModel(
      id: userCred.user!.uid,
      username: username,
      email: email,
      phone: phone,
      address: address,
    );
    await _firestore
        .collection(AppConstants.collectionUsers)
        .doc(userCred.user!.uid)
        .set(userModel.toMap());
    return userModel;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final userCred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _firestore
        .collection(AppConstants.collectionUsers)
        .doc(userCred.user!.uid)
        .get();
    if (!doc.exists) throw Exception('User data not found');
    return UserModel.fromMap(userCred.user!.uid, doc.data()!);
  }

  Future<void> logout() => _auth.signOut();

  Future<int> getUsersCount() async {
    final snapshot = await _firestore
        .collection(AppConstants.collectionUsers)
        .count()
        .get();
    return snapshot.count ?? 0;
  }
}
