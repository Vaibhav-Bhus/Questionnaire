import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import 'local_storage_service.dart';

/// A singleton GetX service that wraps [FirebaseAuth] authentication state.
///
/// Exposes the currently authenticated [User] reactively so any widget
/// or controller can observe auth changes without polling.
class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// A reactive nullable [User] that updates whenever auth state changes.
  final Rx<User?> _firebaseUser = Rx<User?>(null);

  /// The currently authenticated Firebase [User], or `null` if logged out.
  User? get currentUser => _firebaseUser.value;

  /// Convenience getter for the current user's UID. Returns empty string when unauthenticated.
  String get currentUid => currentUser?.uid ?? '';

  @override
  void onInit() {
    super.onInit();
    // Bind the reactive user to the Firebase auth state stream automatically.
    _firebaseUser.bindStream(_auth.authStateChanges());
  }

  /// Signs out the currently authenticated user from Firebase and clears local data.
  Future<void> logout() async {
    final String uid = currentUid;
    if (uid.isNotEmpty) {
      await Get.find<LocalStorageService>().clearUserData(uid);
    }
    await _auth.signOut();
  }
}
