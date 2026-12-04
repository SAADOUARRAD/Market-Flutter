import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Récupérer l'utilisateur actuellement connecté
  User? get currentUser => _auth.currentUser;

  // Récupérer la référence du document utilisateur
  DocumentReference<Map<String, dynamic>> get _userDocument {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecté.');
    }

    return _firestore.collection('users').doc(user.uid);
  }

  // Récupérer les informations personnelles
  Future<UserProfile> getProfile() async {
    final document = await _userDocument.get();

    if (!document.exists) {
      throw StateError('Profil utilisateur introuvable.');
    }

    return UserProfile.fromFirestore(document);
  }

  // Observer les modifications du profil en temps réel
  Stream<UserProfile> getProfileStream() {
    return _userDocument.snapshots().map((document) {
      if (!document.exists) {
        throw StateError('Profil utilisateur introuvable.');
      }

      return UserProfile.fromFirestore(document);
    });
  }

  // Mettre à jour les informations personnelles
  Future<void> updateProfile(UserProfile profile) async {
    final document = _userDocument;

    if (profile.id != document.id) {
      throw StateError('Modification non autorisée.');
    }

    await document.update(profile.toUpdateMap());
  }

  // Modifier le mot de passe de manière sécurisée
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;

    if (user == null || user.email == null) {
      throw StateError('Utilisateur non connecté.');
    }

    if (currentPassword.isEmpty) {
      throw ArgumentError('Veuillez saisir votre mot de passe actuel.');
    }

    if (newPassword.length < 8) {
      throw ArgumentError(
        'Le nouveau mot de passe doit contenir au moins 8 caractères.',
      );
    }

    if (currentPassword == newPassword) {
      throw ArgumentError(
        'Le nouveau mot de passe doit être différent de l’ancien.',
      );
    }

    // Créer les identifiants de réauthentification
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    // Vérifier l'ancien mot de passe
    await user.reauthenticateWithCredential(credential);

    // Enregistrer le nouveau mot de passe
    await user.updatePassword(newPassword);
  }
}
