/// Defines a base User mapping properties specific to Firebase Authentication
/// and their corresponding Firestore Database references.
class UserModel {
  /// The unique UID tied to Firebase Auth.
  final String id;

  /// The email the user registered and signed in with.
  final String email;

  UserModel({required this.id, required this.email});

  /// Serializes the User object into a Firestore-ready data chunk.
  Map<String, dynamic> toMap() {
    return {'id': id, 'email': email};
  }

  /// Maps arbitrary dictionary properties from a Firestore snapshot document.
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(id: id, email: map['email'] ?? '');
  }
}
