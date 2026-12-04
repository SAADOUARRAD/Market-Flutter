import 'package:cloud_firestore/cloud_firestore.dart';

class Clothing {
  final String id;
  final String title;
  final String category;
  final String brand;
  final String size;
  final double price;
  final String imageUrl;

  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.brand,
    required this.size,
    required this.price,
    required this.imageUrl,
  });

  factory Clothing.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;

    return Clothing(
      id: document.id,
      title: data['title'] as String,
      category: data['category'] as String,
      brand: data['brand'] as String,
      size: data['size'] as String,
      price: (data['price'] as num).toDouble(),
      imageUrl: data['imageUrl'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'brand': brand,
      'size': size,
      'price': price,
      'imageUrl': imageUrl,
    };
  }
}
