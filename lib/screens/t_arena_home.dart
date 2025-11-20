// lib/screens/tarena_home.dart
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'withdraw_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

const int MIN_STAKE = 500;

class TarenaHomePage extends StatefulWidget {
  const TarenaHomePage({Key? key}) : super(key: key);

  @override
  State<TarenaHomePage> createState() => _TarenaHomePageState();
}

class _TarenaHomePageState extends State<TarenaHomePage> {
  double walletBalance = 1200.00;
  String selectedFilter = 'All Games';
  String searchQuery = "";

  final List<Map<String, String>> games = [
    {
      'title': 'Free Fire',
      'image': 'https://drive.google.com/uc?export=view&id=150xCEZ38PiK9_NBOcxcZWgG_Q9LCLTOD',
    },
    {
      'title': 'COD Mobile',
      'image': 'https://drive.google.com/uc?export=view&id=1h46nHWliZdjgZwDgW7Il2gMCbG8_B8Uq',
    },
    {
      'title': 'PUBG',
      'image': 'https://drive.google.com/uc?export=view&id=1Zgj7dLB2L79gCOeC--Ioyno51KYtUVk5',
    },
    {
      'title': 'Bloodstrike',
      'image': 'https://drive.google.com/uc?export=view&id=1FYB6GCpHdEwACur4obWc9xRISOIXF33X',
    },
  ];

  // canonical fields used:
  // 'game', 'mode', 'stake' (int), 'creator', 'image', 'description'
  List<Map<String, dynamic>> availableMatches = [
    {
      'game': 'Free Fire',
      'mode': '1v1',
      'stake': 1000,
      'creator': 'Player1',
      'image': 'https://drive.google.com/uc?export=view&id=150xCEZ38PiK9_NBOcxcZWgG_Q9LCLTOD',
    },
    {
      'game': 'COD Mobile',
      'mode': '2v2',
      'stake': 1500,
      'creator': 'Player2',
      'image': 'https://drive.google.com/uc?export=view&id=1h46nHWliZdjgZwDgW7Il2gMCbG8_B8Uq',
    },
  ];

  List<Map<String, String>> recentMatches = [
    {
      'game': 'Free Fire',
      'mode': '1v1',
      'result': 'Win',
      'amount': '+₦1500'
    },
  ];

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _simulateDeposit() {
    setState(() {
      walletBalance += 500;
    });
  }

  void _simulateWithdraw() {
    if (walletBalance < MIN_STAKE) {
      _showSnack('Insufficient balance');
      return;
    }
    setState(() => walletBalance -= MIN_STAKE);
  }

  Future<void> _openCreateMatchPage() async {
    final result = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateMatchScreen(games: games),
      ),
    );

    if (result != null) {
      setState(() {
        // Insert the newly created match at top of available matches
        availableMatches.insert(0, result);
      });
      _showSnack("Match created!");
    }
  }

  // Start a simulated match (used when user joins & plays immediately)
  void _simulateMatch(Map<String, dynamic> match) {
    final stake = match['stake'] as int;
    if (walletBalance < stake) {
      _showSnack("Not enough balance");
      return;
    }

    setState(() {
      walletBalance -= stake;
      recentMatches.insert(0, {
        'game': match['game'],
        'mode': match['mode'],
        'result': 'Pending',
        'amount': '-₦$stake'
      });
    });

    _showSnack("Match started...");

    // Simulate result after a short delay
    Future.delayed(const Duration(seconds: 3), () {
      final rnd = Random().nextBool();
      final resultText = rnd ? "Win" : "Lose";
      final totalPool = stake * 2;
      final fee = (totalPool * 0.20).toInt();
      final winnerAmount = totalPool - fee;
      final amount = rnd ? '+₦$winnerAmount' : '-₦$stake';

      setState(() {
        recentMatches[0]['result'] = resultText;
        recentMatches[0]['amount'] = amount;
      });

      _showSnack("Match finished: $resultText!");
    });
  }

  // Join dialog with "See more" payout breakdown and "Join & Play"
  void _showJoinMatchDialog(Map<String, dynamic> match) {
    final stake = (match['stake'] as int);
    final double totalPool = stake * 2;
    final double fee = totalPool * 0.20;
    final double winnerGets = totalPool - fee;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Join ${match['game']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mode: ${match['mode']}'),
              const SizedBox(height: 6),
              Text('Stake: ₦$stake'),
              const SizedBox(height: 8),
              Text('Creator: ${match['creator']}'),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  // payout breakdown popup
                  showDialog(
                    context: ctx,
                    builder: (ctx2) {
                      return AlertDialog(
                        title: const Text("Payout Breakdown"),
                        content: Text(
                          'Total pool: ₦${totalPool.toStringAsFixed(0)}\n'
                          'Tarena fee (20%): ₦${fee.toStringAsFixed(0)}\n'
                          'Winner receives: ₦${winnerGets.toStringAsFixed(0)}',
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx2), child: const Text('Close'))
                        ],
                      );
                    },
                  );
                },
                child: const Text(
                  'See more',
                  style: TextStyle(decoration: TextDecoration.underline, color: Colors.blueAccent),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                // Play immediately (simulated)
                _simulateMatch(match);
              },
              child: const Text('Join & Play'),
            ),
          ],
        );
      },
    );
  }

  // Combined search + filter logic
  List<Map<String, dynamic>> _applySearchAndFilters() {
    List<Map<String, dynamic>> filtered = [...availableMatches];

    if (selectedFilter != "All Games") {
      filtered = filtered.where((m) => m['game'] == selectedFilter).toList();
    }

    if (searchQuery.isNotEmpty) {
      final text = searchQuery.toLowerCase();
      filtered = filtered.where((m) {
        final game = (m['game'] as String).toLowerCase();
        final mode = (m['mode'] as String).toLowerCase();
        final stake = m['stake'].toString();
        return game.contains(text) || mode.contains(text) || stake.contains(text);
      }).toList();
    }

    return filtered;
  }

  Widget _buildWalletCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(radius: 28, child: Icon(Icons.account_balance_wallet_rounded)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Wallet balance'),
                Text('₦${walletBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ]),
            ),
            Column(
              children: [
                ElevatedButton(onPressed: _simulateDeposit, child: const Text('Deposit')),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: _simulateWithdraw, child: const Text('Withdraw')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailableMatchesGrid(List<Map<String, dynamic>> matchList) {
    if (matchList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: Text("No matches found")),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: matchList.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 160,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (ctx, i) {
        final match = matchList[i];
        final image = match['image'] as String?;
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showJoinMatchDialog(match),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image != null && image.isNotEmpty)
                    Image.network(image, fit: BoxFit.cover)
                  else
                    Container(color: Colors.blueGrey[800]),
                  Container(color: Colors.black.withOpacity(0.35)),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(match['game'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(match['mode'], style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text('₦${match['stake']}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentMatchTile(Map<String, String> m) {
    final color = m['result'] == 'Win' ? Colors.green : (m['result'] == 'Lose' ? Colors.red : Colors.orange);
    return ListTile(
      leading: CircleAvatar(child: Text(m['game']![0])),
      title: Text('${m['game']} — ${m['mode']}'),
      subtitle: Text(m['result'] ?? ''),
      trailing: Text(m['amount'] ?? '', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredMatches = _applySearchAndFilters();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tarena"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildWalletCard(),
            const SizedBox(height: 12),

            // SEARCH BAR
            TextField(
              decoration: InputDecoration(
                hintText: 'Search by game, mode, stake',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) => setState(() => searchQuery = val),
            ),
            const SizedBox(height: 12),

            // FILTER DROPDOWN
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Available Matches', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: selectedFilter,
                items: ['All Games', ...games.map((g) => g['title']!).toList()].map((game) => DropdownMenuItem(value: game, child: Text(game))).toList(),
                onChanged: (val) => setState(() => selectedFilter = val!),
              ),
            ]),
            const SizedBox(height: 10),

            // AVAILABLE MATCHES (grid)
            Expanded(child: _buildAvailableMatchesGrid(filteredMatches)),
            const SizedBox(height: 12),

            // RECENT MATCHES
            const Text('Recent Matches', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: ListView.separated(
                itemCount: recentMatches.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (ctx, i) => _buildRecentMatchTile(recentMatches[i]),
              ),
            ),
          ]),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateMatchPage,
        icon: const Icon(Icons.sports_esports),
        label: const Text('Create Match'),
      ),
    );
  }
}

// --------------------------
// CREATE MATCH SCREEN
// --------------------------
class CreateMatchScreen extends StatefulWidget {
  final List<Map<String, String>> games;
  const CreateMatchScreen({Key? key, required this.games}) : super(key: key);

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedGame;
  String selectedMode = '1v1';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<String> matchTypes = ['1v1', '2v2', '4v4'];

  @override
  void initState() {
    super.initState();
    _amountController.text = MIN_STAKE.toString();
    selectedGame = null; // show hint "Select a game"
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final gameInfo = widget.games.firstWhere((g) => g['title'] == selectedGame, orElse: () => {});
    final image = gameInfo['image'] ?? '';

    final matchData = {
      'game': selectedGame,
      'mode': selectedMode,
      'stake': int.parse(_amountController.text.trim()),
      'creator': 'You',
      'description': _descriptionController.text.trim(),
      'image': image,
    };

    Navigator.pop(context, matchData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Match')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: selectedGame,
                hint: const Text('Select a game'),
                decoration: const InputDecoration(labelText: 'Game'),
                items: widget.games.map((g) => DropdownMenuItem(value: g['title'], child: Text(g['title']!))).toList(),
                onChanged: (v) => setState(() => selectedGame = v),
                validator: (v) => (v == null || v.isEmpty) ? 'Please select a game' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedMode,
                decoration: const InputDecoration(labelText: 'Match Type'),
                items: matchTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => setState(() => selectedMode = v ?? '1v1'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stake (₦)'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null) return 'Enter an amount';
                  if (n < MIN_STAKE) return 'Minimum stake is ₦$MIN_STAKE';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Short description / rules (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _submit, child: const Text('Create Match')),
            ],
          ),
        ),
      ),
    );
  }
}
