import 'package:hokm/features/game/domain/models/player.dart';

/// رکورد خلاصه یک مسابقه پایان‌یافته برای تاریخچه
class MatchHistoryEntry {
  const MatchHistoryEntry({
    required this.dateIso,
    required this.difficulty,
    required this.teamAScore,
    required this.teamBScore,
    required this.won,
  });

  final String dateIso;
  final AiDifficulty difficulty;
  final int teamAScore;
  final int teamBScore;
  final bool won;

  Map<String, dynamic> toJson() => {
        'dateIso': dateIso,
        'difficulty': difficulty.name,
        'teamAScore': teamAScore,
        'teamBScore': teamBScore,
        'won': won,
      };

  factory MatchHistoryEntry.fromJson(Map<String, dynamic> json) =>
      MatchHistoryEntry(
        dateIso: json['dateIso'] as String,
        difficulty: AiDifficulty.fromJson(json['difficulty'] as String),
        teamAScore: json['teamAScore'] as int,
        teamBScore: json['teamBScore'] as int,
        won: json['won'] as bool,
      );
}

/// آمار کلی بازیکن
class MatchStats {
  const MatchStats({
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.roundsWon = 0,
    this.kotsScored = 0,
    this.history = const [],
  });

  final int gamesPlayed;
  final int gamesWon;
  final int roundsWon;
  final int kotsScored;
  final List<MatchHistoryEntry> history;

  int get gamesLost => gamesPlayed - gamesWon;

  double get winRate => gamesPlayed == 0 ? 0 : (gamesWon / gamesPlayed) * 100;

  MatchStats recordRound({required bool wonRound, required bool scoredKot}) =>
      MatchStats(
        gamesPlayed: gamesPlayed,
        gamesWon: gamesWon,
        roundsWon: roundsWon + (wonRound ? 1 : 0),
        kotsScored: kotsScored + (scoredKot ? 1 : 0),
        history: history,
      );

  MatchStats recordMatchEnd({
    required bool won,
    required AiDifficulty difficulty,
    required int teamAScore,
    required int teamBScore,
  }) {
    final entry = MatchHistoryEntry(
      dateIso: DateTime.now().toIso8601String(),
      difficulty: difficulty,
      teamAScore: teamAScore,
      teamBScore: teamBScore,
      won: won,
    );
    final updatedHistory = [entry, ...history].take(20).toList();
    return MatchStats(
      gamesPlayed: gamesPlayed + 1,
      gamesWon: gamesWon + (won ? 1 : 0),
      roundsWon: roundsWon,
      kotsScored: kotsScored,
      history: updatedHistory,
    );
  }

  Map<String, dynamic> toJson() => {
        'gamesPlayed': gamesPlayed,
        'gamesWon': gamesWon,
        'roundsWon': roundsWon,
        'kotsScored': kotsScored,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory MatchStats.fromJson(Map<String, dynamic> json) => MatchStats(
        gamesPlayed: json['gamesPlayed'] as int? ?? 0,
        gamesWon: json['gamesWon'] as int? ?? 0,
        roundsWon: json['roundsWon'] as int? ?? 0,
        kotsScored: json['kotsScored'] as int? ?? 0,
        history: (json['history'] as List<dynamic>? ?? [])
            .map((e) => MatchHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
