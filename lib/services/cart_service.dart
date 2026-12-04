import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item.dart';
import '../models/clothing.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Récupérer le panier de l'utilisateur connecté
  CollectionReference<Map<String, dynamic>> get _cartCollection {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecté.');
    }

    return _firestore.collection('users').doc(user.uid).collection('cart');
  }

  // Récupérer les articles du panier en temps réel
  Stream<List<CartItem>> getCartItems() {
    return _cartCollection.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => CartItem.fromFirestore(doc)).toList(),
    );
  }

  // Ajouter un vêtement au panier
  Future<void> addToCart(Clothing clothing) async {
    final document = _cartCollection.doc(clothing.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);

      if (snapshot.exists) {
        final data = snapshot.data()!;

        final currentQuantity = (data['quantity'] as num).toInt();

        transaction.update(document, {'quantity': currentQuantity + 1});
      } else {
        final cartItem = CartItem.fromClothing(clothing);

        transaction.set(document, cartItem.toMap());
      }
    });
  }

  // Augmenter la quantité
  Future<void> increaseQuantity(String itemId) async {
    await _cartCollection.doc(itemId).update({
      'quantity': FieldValue.increment(1),
    });
  }

  // Diminuer la quantité
  Future<void> decreaseQuantity(String itemId) async {
    final document = _cartCollection.doc(itemId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);

      if (!snapshot.exists) {
        return;
      }

      final data = snapshot.data()!;

      final quantity = (data['quantity'] as num).toInt();

      if (quantity > 1) {
        transaction.update(document, {'quantity': quantity - 1});
      } else {
        transaction.delete(document);
      }
    });
  }

  // Supprimer un article du panier
  Future<void> removeFromCart(String itemId) async {
    await _cartCollection.doc(itemId).delete();
  }

  // Vider entièrement le panier
  Future<void> clearCart() async {
    final snapshot = await _cartCollection.get();

    final batch = _firestore.batch();

    for (final document in snapshot.docs) {
      batch.delete(document.reference);
    }

    await batch.commit();
  }

  // Calculer le montant total du panier
  double calculateTotal(List<CartItem> items) {
    return items.fold<double>(0.0, (total, item) => total + item.totalPrice);
  }

  // Calculer le nombre total d'articles
  int calculateItemCount(List<CartItem> items) {
    return items.fold<int>(0, (total, item) => total + item.quantity);
  }
}
