import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String login;
  final String email;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  const UserProfile({
    required this.id,
    required this.login,
    required this.email,
    required this.birthday,
    required this.address,
    required this.postalCode,
    required this.city,
  });

  // Convertir un document Firestore en objet UserProfile
  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;

    return UserProfile(
      id: document.id,
      login: data['login'] as String? ?? '',
      email: data['email'] as String? ?? '',
      birthday: data['birthday'] as String? ?? '',
      address: data['address'] as String? ?? '',
      postalCode: data['postalCode'] as String? ?? '',
      city: data['city'] as String? ?? '',
    );
  }

  // Informations modifiables dans Firebase
  Map<String, dynamic> toUpdateMap() {
    return {
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    };
  }

  // Créer une copie du profil avec les nouvelles informations
  UserProfile copyWith({
    String? birthday,
    String? address,
    String? postalCode,
    String? city,
  }) {
    return UserProfile(
      id: id,
      login: login,
      email: email,
      birthday: birthday ?? this.birthday,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
    );
  }
}
