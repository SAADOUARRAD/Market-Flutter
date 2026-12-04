import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';

class ClothingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _clothesCollection =>
      _firestore.collection('clothes');

  // Recuperer les vetements en temps reel
  Stream<List<Clothing>> getClothes() {
    return _clothesCollection
        .orderBy('title')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Clothing.fromFirestore(doc)).toList(),
        );
  }

  // Recuperer un vetement par son identifiant
  Future<Clothing?> getClothingById(String id) async {
    final document = await _clothesCollection.doc(id).get();

    if (!document.exists) {
      return null;
    }

    return Clothing.fromFirestore(document);
  }

  // Ajouter un nouveau vetement
  Future<String> addClothing({
    required String title,
    required String category,
    required String brand,
    required String size,
    required double price,
    required String imageUrl,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecte.');
    }

    if (title.trim().isEmpty ||
        category.trim().isEmpty ||
        brand.trim().isEmpty ||
        size.trim().isEmpty ||
        imageUrl.isEmpty) {
      throw ArgumentError('Tous les champs sont obligatoires.');
    }

    if (!price.isFinite || price <= 0) {
      throw ArgumentError('Le prix doit etre positif.');
    }

    final document = _clothesCollection.doc();

    final clothing = Clothing(
      id: document.id,
      title: title.trim(),
      category: category.trim(),
      brand: brand.trim(),
      size: size.trim(),
      price: price,
      imageUrl: imageUrl,
    );

    await document.set({
      ...clothing.toMap(),
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }
}
