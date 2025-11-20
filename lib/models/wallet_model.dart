class Wallet {
  final String userId;
  double balance;

  Wallet({
    required this.userId,
    required this.balance,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'balance': balance,
    };
  }

  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      userId: map['userId'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
    );
  }
}
