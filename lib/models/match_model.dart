// lib/models/match_model.dart
// Structure for game matches (1v1, 2v2, tournaments, etc.)

class MatchModel {
  final String id;
  final String gameName;        // e.g., "Free Fire", "CODM"
  final String mode;            // e.g., "1v1", "2v2", "Tournament"
  final double stake;           // Amount per player
  final String status;          // "waiting", "in_progress", "completed"
  final List<String> players;   // Player IDs
  final String? winnerId;       // ID of winner (null until finished)
  final DateTime createdAt;

  MatchModel({
    required this.id,
    required this.gameName,
    required this.mode,
    required this.stake,
    required this.status,
    required this.players,
    this.winnerId,
    required this.createdAt,
  });

  // Convert Firestore document → MatchModel
  factory MatchModel.fromMap(Map<String, dynamic> data, String documentId) {
    return MatchModel(
      id: documentId,
      gameName: data['gameName'] ?? '',
      mode: data['mode'] ?? '1v1',
      stake: (data['stake'] ?? 0).toDouble(),
      status: data['status'] ?? 'waiting',
      players: List<String>.from(data['players'] ?? []),
      winnerId: data['winnerId'],
      createdAt: DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  // Convert MatchModel → Map (to upload to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'gameName': gameName,
      'mode': mode,
      'stake': stake,
      'status': status,
      'players': players,
      'winnerId': winnerId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
