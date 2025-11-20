import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_model.dart';

class WalletService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createWallet(String userId) async {
    final doc = _db.collection('wallets').doc(userId);
    await doc.set({'userId': userId, 'balance': 0});
  }

  Future<Wallet> getWallet(String userId) async {
    final doc = await _db.collection('wallets').doc(userId).get();
    if (doc.exists) {
      return Wallet.fromMap(doc.data()!);
    } else {
      await createWallet(userId);
      return Wallet(userId: userId, balance: 0);
    }
  }

  Future<void> updateBalance(String userId, double newBalance) async {
    await _db.collection('wallets').doc(userId).update({'balance': newBalance});
  }
}
