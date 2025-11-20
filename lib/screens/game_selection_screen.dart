import 'package:flutter/material.dart';
import 'match_setup_screen.dart';

class GameSelectionScreen extends StatelessWidget {
  const GameSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final games = [
      {"name": "Free Fire", "icon": Icons.local_fire_department},
      {"name": "Call of Duty Mobile", "icon": Icons.sports_martial_arts},
      {"name": "PUBG Mobile", "icon": Icons.sports_esports},
      {"name": "FIFA", "icon": Icons.sports_soccer},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Select Game")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(game["icon"] as IconData, size: 32),
              title: Text(game["name"].toString(), style: const TextStyle(fontSize: 18)),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MatchSetupScreen(gameName: game["name"].toString()),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
