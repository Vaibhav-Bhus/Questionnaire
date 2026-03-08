import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/firebase_constants.dart';
import '../../core/repositories/repository_interfaces.dart';
import '../../data/models/user_model.dart';

/// Firebase Implementation of the Authentication contract.
class AuthRepository implements IAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> signUp(
    String email,
    String password,
    UserModel userModel,
  ) async {
    final UserCredential userCredential = await _auth
        .createUserWithEmailAndPassword(email: email, password: password);

    final User? user = userCredential.user;
    if (user != null) {
      // Ensure the model persists the actual Firebase UID
      final actualUserModel = UserModel(id: user.uid, email: email);

      await _firestore
          .collection(FirebaseConstants.usersCollection)
          .doc(user.uid)
          .set(actualUserModel.toMap());
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
