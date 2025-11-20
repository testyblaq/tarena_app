import 'package:flutter/material.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({Key? key}) : super(key: key);

  // Simulated match history data
  final List<Map<String, dynamic>> matchHistory = const [
    {
      "title": "Won 1v1 Match",
      "amount": 1500,
      "status": "Won",
      "date": "Yesterday",
    },
    {
      "title": "Joined 2v2 Match",
      "amount": 0,
      "status": "Pending",
      "date": "Yesterday",
    },
    {
      "title": "Won 1v2 Match",
      "amount": 2000,
      "status": "Won",
      "date": "2 days ago",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Matches History")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: matchHistory.isEmpty
            ? const Center(
                child: Text(
                  "No match history yet",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: matchHistory.length,
                itemBuilder: (context, index) {
                  final match = matchHistory[index];
                  final bool won = match['status'] == "Won";
                  final bool pending = match['status'] == "Pending";

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: pending
                            ? Colors.orange
                            : won
                                ? Colors.green
                                : Colors.grey,
                        child: Icon(
                          pending
                              ? Icons.hourglass_top
                              : won
                                  ? Icons.check
                                  : Icons.close,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(match['title']),
                      subtitle: Text(match['date']),
                      trailing: won
                          ? Text(
                              "+₦${match['amount']}",
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold),
                            )
                          : pending
                              ? const Text(
                                  "Pending",
                                  style: TextStyle(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold),
                                )
                              : null,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
