import 'package:cloud_firestore/cloud_firestore.dart';

import 'clothing.dart';

class CartItem {
  final String id;
  final String clothingId;
  final String title;
  final String brand;
  final String size;
  final String category;
  final String imageUrl;
  final double price;
  final int quantity;

  const CartItem({
    required this.id,
    required this.clothingId,
    required this.title,
    required this.brand,
    required this.size,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  // Calcul du prix total de l'article
  double get totalPrice => price * quantity;

  // Créer un article du panier depuis un vêtement
  factory CartItem.fromClothing(Clothing clothing) {
    return CartItem(
      id: clothing.id,
      clothingId: clothing.id,
      title: clothing.title,
      brand: clothing.brand,
      size: clothing.size,
      category: clothing.category,
      imageUrl: clothing.imageUrl,
      price: clothing.price,
      quantity: 1,
    );
  }

  // Récupérer un article depuis Firestore
  factory CartItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;

    return CartItem(
      id: document.id,
      clothingId: data['clothingId'] as String,
      title: data['title'] as String,
      brand: data['brand'] as String,
      size: data['size'] as String,
      category: data['category'] as String,
      imageUrl: data['imageUrl'] as String,
      price: (data['price'] as num).toDouble(),
      quantity: (data['quantity'] as num).toInt(),
    );
  }

  // Transformer l'article en document Firestore
  Map<String, dynamic> toMap() {
    return {
      'clothingId': clothingId,
      'title': title,
      'brand': brand,
      'size': size,
      'category': category,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }
}
