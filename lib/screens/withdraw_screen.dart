import 'package:flutter/material.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController accountController = TextEditingController();

  final int minWithdraw = 500;

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _processWithdraw() {
    final enteredAmount = double.tryParse(amountController.text);

    if (enteredAmount == null || enteredAmount <= 0) {
      _showSnack("Enter a valid amount");
      return;
    }

    if (enteredAmount < minWithdraw) {
      _showSnack("Minimum withdrawal is ₦$minWithdraw");
      return;
    }

    if (accountController.text.isEmpty) {
      _showSnack("Enter your bank account number");
      return;
    }

    // Return the amount to WalletScreen
    Navigator.pop(context, enteredAmount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Withdraw Funds")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Amount (₦)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: accountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Bank Account Number",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _processWithdraw,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Withdraw"),
            )
          ],
        ),
      ),
    );
  }
}
