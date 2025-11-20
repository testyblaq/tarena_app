// lib/services/match_service.dart
// Handles match creation, joining, and payout logic for Tarena

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/match_model.dart';
import '../services/wallet_service.dart';
import '../constants.dart';

class MatchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final WalletService _walletService = WalletService();

  // 🔹 Create a new match
  Future<void> createMatch({
    required String creatorId,
    required String gameName,
    required String mode,
    required double stake,
  }) async {
    if (stake < minimumStake) {
      throw Exception('Minimum stake is ₦${minimumStake.toStringAsFixed(0)}');
    }

    // Check creator's wallet
    final balance = await _walletService.getWalletBalance(creatorId);
    if (balance < stake) throw Exception('Insufficient balance');

    // Deduct stake
    await _walletService.withdraw(creatorId, stake);

    // Create match document
    final match = MatchModel(
      id: '',
      gameName: gameName,
      mode: mode,
      stake: stake,
      status: 'waiting',
      players: [creatorId],
      createdAt: DateTime.now(),
    );

    await _firestore.collection('matches').add(match.toMap());
  }

  // 🔹 Join a match
  Future<void> joinMatch({
    required String matchId,
    required String playerId,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    final doc = await matchRef.get();

    if (!doc.exists) throw Exception('Match not found');
    final match = MatchModel.fromMap(doc.data()!, doc.id);

    if (match.status != 'waiting') throw Exception('Match already started');
    if (match.players.contains(playerId)) throw Exception('Already joined');

    // Deduct stake from player
    await _walletService.withdraw(playerId, match.stake);

    // Update match players
    final updatedPlayers = [...match.players, playerId];
    await matchRef.update({'players': updatedPlayers});

    // Start match if slots filled
    if (updatedPlayers.length >= 2) {
      await matchRef.update({'status': 'in_progress'});
    }
  }

  // 🔹 End match and pay winner
  Future<void> endMatch({
    required String matchId,
    required String winnerId,
  }) async {
    final matchRef = _firestore.collection('matches').doc(matchId);
    final doc = await matchRef.get();

    if (!doc.exists) throw Exception('Match not found');
    final match = MatchModel.fromMap(doc.data()!, doc.id);

    // Credit winner
    await _walletService.creditWinner(winnerId, match.stake);

    // Mark match as completed
    await matchRef.update({
      'status': 'completed',
      'winnerId': winnerId,
    });
  }
}
