import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/models/trick.dart';

/// مراحل مختلف جریان بازی حکم
enum GamePhase {
  selectingTrump, // حاکم باید پس از دیدن ۵ برگ اول حکم را انتخاب کند
  playing, // بازیکنان به نوبت برگ بازی می‌کنند
  trickComplete, // ۴ برگ کامل شده و برنده دور مشخص است
  roundComplete, // یک دست (۷ دور) به پایان رسیده است
  matchComplete; // یک تیم به ۷ امتیاز رسیده و بازی تمام شده است

  static GamePhase fromJson(String value) => GamePhase.values.firstWhere(
        (p) => p.name == value,
        orElse: () => GamePhase.selectingTrump,
      );
}

/// نتیجه یک دست
class RoundResult {
  const RoundResult({
    required this.roundNumber,
    required this.winningTeam,
    required this.teamATricks,
    required this.teamBTricks,
    required this.pointsAwarded,
    required this.isKot,
    required this.isHakemKot,
    required this.nextHakem,
  });

  final int roundNumber;
  final Team winningTeam;
  final int teamATricks;
  final int teamBTricks;
  final int pointsAwarded;
  final bool isKot;
  final bool isHakemKot;
  final PlayerSeat nextHakem;

  Map<String, dynamic> toJson() => {
        'roundNumber': roundNumber,
        'winningTeam': winningTeam.name,
        'teamATricks': teamATricks,
        'teamBTricks': teamBTricks,
        'pointsAwarded': pointsAwarded,
        'isKot': isKot,
        'isHakemKot': isHakemKot,
        'nextHakem': nextHakem.name,
      };

  factory RoundResult.fromJson(Map<String, dynamic> json) => RoundResult(
        roundNumber: json['roundNumber'] as int,
        winningTeam: Team.fromJson(json['winningTeam'] as String),
        teamATricks: json['teamATricks'] as int,
        teamBTricks: json['teamBTricks'] as int,
        pointsAwarded: json['pointsAwarded'] as int,
        isKot: json['isKot'] as bool,
        isHakemKot: json['isHakemKot'] as bool,
        nextHakem: PlayerSeat.fromJson(json['nextHakem'] as String),
      );
}

/// وضعیت کامل و قابل ذخیره‌سازی یک مسابقه حکم
class GameState {
  const GameState({
    required this.difficulty,
    required this.phase,
    required this.players,
    required this.hakem,
    required this.currentTurn,
    required this.trumpSuit,
    required this.currentTrick,
    required this.completedTricks,
    required this.remainingDeck,
    required this.teamATricks,
    required this.teamBTricks,
    required this.teamAScore,
    required this.teamBScore,
    required this.roundNumber,
    required this.targetScore,
    this.lastRoundResult,
    this.winningTeam,
    this.hintCard,
    this.statusMessage,
  });

  final AiDifficulty difficulty;
  final GamePhase phase;
  final List<Player> players;
  final PlayerSeat hakem;
  final PlayerSeat currentTurn;
  final Suit? trumpSuit;
  final Trick currentTrick;
  final List<Trick> completedTricks;
  final List<PlayingCard> remainingDeck;
  final int teamATricks;
  final int teamBTricks;
  final int teamAScore;
  final int teamBScore;
  final int roundNumber;
  final int targetScore;
  final RoundResult? lastRoundResult;
  final Team? winningTeam;
  final PlayingCard? hintCard;
  final String? statusMessage;

  Player playerAt(PlayerSeat seat) => players[seat.indexValue];

  Player get humanPlayer => players[PlayerSeat.south.indexValue];

  bool get isHumanTurn =>
      (phase == GamePhase.playing && currentTurn == PlayerSeat.south) ||
      (phase == GamePhase.selectingTrump && hakem == PlayerSeat.south);

  GameState copyWith({
    AiDifficulty? difficulty,
    GamePhase? phase,
    List<Player>? players,
    PlayerSeat? hakem,
    PlayerSeat? currentTurn,
    Suit? trumpSuit,
    bool clearTrump = false,
    Trick? currentTrick,
    List<Trick>? completedTricks,
    List<PlayingCard>? remainingDeck,
    int? teamATricks,
    int? teamBTricks,
    int? teamAScore,
    int? teamBScore,
    int? roundNumber,
    int? targetScore,
    RoundResult? lastRoundResult,
    bool clearLastRoundResult = false,
    Team? winningTeam,
    bool clearWinningTeam = false,
    PlayingCard? hintCard,
    bool clearHint = false,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) =>
      GameState(
        difficulty: difficulty ?? this.difficulty,
        phase: phase ?? this.phase,
        players: players ?? this.players,
        hakem: hakem ?? this.hakem,
        currentTurn: currentTurn ?? this.currentTurn,
        trumpSuit: clearTrump ? null : (trumpSuit ?? this.trumpSuit),
        currentTrick: currentTrick ?? this.currentTrick,
        completedTricks: completedTricks ?? this.completedTricks,
        remainingDeck: remainingDeck ?? this.remainingDeck,
        teamATricks: teamATricks ?? this.teamATricks,
        teamBTricks: teamBTricks ?? this.teamBTricks,
        teamAScore: teamAScore ?? this.teamAScore,
        teamBScore: teamBScore ?? this.teamBScore,
        roundNumber: roundNumber ?? this.roundNumber,
        targetScore: targetScore ?? this.targetScore,
        lastRoundResult: clearLastRoundResult
            ? null
            : (lastRoundResult ?? this.lastRoundResult),
        winningTeam:
            clearWinningTeam ? null : (winningTeam ?? this.winningTeam),
        hintCard: clearHint ? null : (hintCard ?? this.hintCard),
        statusMessage:
            clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      );

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty.name,
        'phase': phase.name,
        'players': players.map((p) => p.toJson()).toList(),
        'hakem': hakem.name,
        'currentTurn': currentTurn.name,
        'trumpSuit': trumpSuit?.name,
        'currentTrick': currentTrick.toJson(),
        'completedTricks': completedTricks.map((t) => t.toJson()).toList(),
        'remainingDeck': remainingDeck.map((c) => c.toJson()).toList(),
        'teamATricks': teamATricks,
        'teamBTricks': teamBTricks,
        'teamAScore': teamAScore,
        'teamBScore': teamBScore,
        'roundNumber': roundNumber,
        'targetScore': targetScore,
        'lastRoundResult': lastRoundResult?.toJson(),
        'winningTeam': winningTeam?.name,
      };

  factory GameState.fromJson(Map<String, dynamic> json) => GameState(
        difficulty: AiDifficulty.fromJson(json['difficulty'] as String),
        phase: GamePhase.fromJson(json['phase'] as String),
        players: (json['players'] as List<dynamic>)
            .map((e) => Player.fromJson(e as Map<String, dynamic>))
            .toList(),
        hakem: PlayerSeat.fromJson(json['hakem'] as String),
        currentTurn: PlayerSeat.fromJson(json['currentTurn'] as String),
        trumpSuit: json['trumpSuit'] != null
            ? Suit.fromJson(json['trumpSuit'] as String)
            : null,
        currentTrick:
            Trick.fromJson(json['currentTrick'] as Map<String, dynamic>),
        completedTricks: (json['completedTricks'] as List<dynamic>)
            .map((e) => Trick.fromJson(e as Map<String, dynamic>))
            .toList(),
        remainingDeck: (json['remainingDeck'] as List<dynamic>)
            .map((e) => PlayingCard.fromJson(e as Map<String, dynamic>))
            .toList(),
        teamATricks: json['teamATricks'] as int,
        teamBTricks: json['teamBTricks'] as int,
        teamAScore: json['teamAScore'] as int,
        teamBScore: json['teamBScore'] as int,
        roundNumber: json['roundNumber'] as int,
        targetScore: json['targetScore'] as int? ?? 7,
        lastRoundResult: json['lastRoundResult'] != null
            ? RoundResult.fromJson(
                json['lastRoundResult'] as Map<String, dynamic>)
            : null,
        winningTeam: json['winningTeam'] != null
            ? Team.fromJson(json['winningTeam'] as String)
            : null,
      );
}
