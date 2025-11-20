import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'deposit_screen.dart';
import 'withdraw_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double walletBalance = 0.0;
  final int minStake = 500;
  final String currencySymbol = '₦';

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  // Load balance
  Future<void> _loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      walletBalance = prefs.getDouble('walletBalance') ?? 0.0;
    });
  }

  // Save balance
  Future<void> _saveBalance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('walletBalance', walletBalance);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Handle deposit
  Future<void> _openDeposit() async {
    final result = await Navigator.push<double?>(
      context,
      MaterialPageRoute(builder: (_) => const DepositScreen()),
    );

    if (result != null) {
      setState(() {
        walletBalance += result;
      });
      await _saveBalance();
      _showSnack('Deposit successful! +$currencySymbol${result.toStringAsFixed(2)}');
    }
  }

  // NEW withdraw system
  Future<void> _withdraw() async {
    final amount = await Navigator.push<double?>(
      context,
      MaterialPageRoute(builder: (_) => const WithdrawScreen()),
    );

    if (amount == null) return; // user cancelled

    if (amount > walletBalance) {
      _showSnack("Insufficient balance for this withdrawal");
      return;
    }

    setState(() {
      walletBalance -= amount;
    });
    await _saveBalance();

    _showSnack("Withdrawal Request Submitted: ₦${amount.toStringAsFixed(2)}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Wallet")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text("Current Balance", style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      "$currencySymbol${walletBalance.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: _openDeposit,
                          child: const Text("Deposit"),
                        ),
                        OutlinedButton(
                          onPressed: _withdraw,
                          child: const Text("Withdraw"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Minimum stake for matches is ₦500",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Recent Transactions",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                children: const [
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.arrow_downward)),
                    title: Text("Deposit — ₦2,000"),
                    subtitle: Text("Yesterday"),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.sports_esports)),
                    title: Text("Match Won — ₦1,500"),
                    subtitle: Text("Yesterday"),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.arrow_upward)),
                    title: Text("Withdraw — ₦1,000"),
                    subtitle: Text("2 days ago"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
