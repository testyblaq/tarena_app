// lib/models/user_model.dart
// Defines the structure of a Tarena user for Firebase Firestore

class UserModel {
  final String id;
  final String username;
  final String email;
  final String country;
  final String currencySymbol;
  final double walletBalance;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.country,
    required this.currencySymbol,
    required this.walletBalance,
  });

  // Convert Firestore document → UserModel
  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      id: documentId,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      country: data['country'] ?? 'Nigeria',
      currencySymbol: data['currencySymbol'] ?? '₦',
      walletBalance: (data['walletBalance'] ?? 0).toDouble(),
    );
  }

  // Convert UserModel → Map (to upload to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'country': country,
      'currencySymbol': currencySymbol,
      'walletBalance': walletBalance,
    };
  }
}
