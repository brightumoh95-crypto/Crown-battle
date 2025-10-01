enum GameType {
  whot,
  ludo,
  chess,
  draft,
  trivia,
  ticTacToe,
}

enum MatchMode {
  solo,
  pvp,
  tournament,
  friendly,
}

enum MatchStatus {
  waiting,
  inProgress,
  completed,
  cancelled,
}

class GameMatch {
  final String matchId;
  final GameType gameType;
  final MatchMode mode;
  final MatchStatus status;
  final List<String> playerIds;
  final Map<String, int> stakes;
  final String? winnerId;
  final Map<String, int> scores;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? tournamentId;

  GameMatch({
    required this.matchId,
    required this.gameType,
    required this.mode,
    required this.status,
    required this.playerIds,
    required this.stakes,
    this.winnerId,
    required this.scores,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.tournamentId,
  });

  factory GameMatch.fromJson(Map<String, dynamic> json) {
    return GameMatch(
      matchId: json['matchId'] ?? '',
      gameType: GameType.values[json['gameType'] ?? 0],
      mode: MatchMode.values[json['mode'] ?? 0],
      status: MatchStatus.values[json['status'] ?? 0],
      playerIds: List<String>.from(json['playerIds'] ?? []),
      stakes: Map<String, int>.from(json['stakes'] ?? {}),
      winnerId: json['winnerId'],
      scores: Map<String, int>.from(json['scores'] ?? {}),
      createdAt: DateTime.parse(json['createdAt']),
      startedAt: json['startedAt'] != null ? DateTime.parse(json['startedAt']) : null,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      tournamentId: json['tournamentId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'matchId': matchId,
      'gameType': gameType.index,
      'mode': mode.index,
      'status': status.index,
      'playerIds': playerIds,
      'stakes': stakes,
      'winnerId': winnerId,
      'scores': scores,
      'createdAt': createdAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'tournamentId': tournamentId,
    };
  }
}
