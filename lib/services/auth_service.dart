import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> login({required String login, required String password}) async {
    final username = login.trim().toLowerCase();

    if (username.isEmpty || password.isEmpty) {
      throw Exception('Veuillez remplir tous les champs.');
    }

    final email = '$username@market.example';

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      await _auth.signOut();
      throw Exception('Connexion impossible.');
    }

    try {
      final profile = await _firestore.collection('users').doc(user.uid).get();

      if (!profile.exists || profile.data()?['login'] != username) {
        throw Exception('Profil utilisateur introuvable.');
      }

      return user;
    } catch (_) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
