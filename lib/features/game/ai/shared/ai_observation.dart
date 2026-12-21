import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/models/trick.dart';
import 'package:hokm/features/game/domain/rules/deck_builder.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// نمای اطلاعاتی کاملاً منصفانه و قانونی برای هوش مصنوعی
/// این کلاس هیچ دسترسی‌ای به برگ‌های پنهان سایر بازیکنان ندارد.
class AiObservation {
  const AiObservation({
    required this.selfSeat,
    required this.selfHand,
    required this.trumpSuit,
    required this.currentTrick,
    required this.completedTricks,
    required this.hakem,
    required this.teamATricks,
    required this.teamBTricks,
    required this.teamAScore,
    required this.teamBScore,
    required this.targetScore,
  });

  final PlayerSeat selfSeat;
  final List<PlayingCard> selfHand;
  final Suit trumpSuit;
  final Trick currentTrick;
  final List<Trick> completedTricks;
  final PlayerSeat hakem;
  final int teamATricks;
  final int teamBTricks;
  final int teamAScore;
  final int teamBScore;
  final int targetScore;

  factory AiObservation.fromGameState({
    required GameState state,
    required PlayerSeat seat,
  }) {
    final self = state.playerAt(seat);
    return AiObservation(
      selfSeat: seat,
      selfHand: List<PlayingCard>.unmodifiable(self.hand),
      trumpSuit: state.trumpSuit!,
      currentTrick: state.currentTrick,
      completedTricks: List<Trick>.unmodifiable(state.completedTricks),
      hakem: state.hakem,
      teamATricks: state.teamATricks,
      teamBTricks: state.teamBTricks,
      teamAScore: state.teamAScore,
      teamBScore: state.teamBScore,
      targetScore: state.targetScore,
    );
  }

  List<PlayingCard> get legalMoves => HokmRules.getLegalMoves(
        hand: selfHand,
        currentTrick: currentTrick,
      );

  Team get myTeam => selfSeat.team;

  int get myTricks => myTeam == Team.teamA ? teamATricks : teamBTricks;

  int get enemyTricks => myTeam == Team.teamA ? teamBTricks : teamATricks;

  /// تمامی برگ‌های علنی که تاکنون بازی شده‌اند
  Set<PlayingCard> get playedCards {
    final seen = <PlayingCard>{};
    for (final trick in completedTricks) {
      for (final p in trick.plays) {
        seen.add(p.card);
      }
    }
    for (final p in currentTrick.plays) {
      seen.add(p.card);
    }
    return seen;
  }

  /// برگ‌هایی که هنوز نه در دست خودمان هستند و نه بازی شده‌اند
  List<PlayingCard> get unseenCards {
    final known = {...playedCards, ...selfHand};
    return DeckBuilder.createStandardDeck()
        .where((c) => !known.contains(c))
        .toList();
  }

  /// تشخیص خال‌هایی که بازیکنان قطعاً در آن‌ها نبریده‌اند (خالی هستند)
  Map<PlayerSeat, Set<Suit>> inferVoidSuits() {
    final voids = <PlayerSeat, Set<Suit>>{
      for (final seat in PlayerSeat.values) seat: <Suit>{},
    };
    final allTricks = [...completedTricks, currentTrick];
    for (final trick in allTricks) {
      final lead = trick.leadSuit;
      if (lead == null) continue;
      for (final play in trick.plays) {
        if (play.card.suit != lead) {
          voids[play.seat]!.add(lead);
        }
      }
    }
    return voids;
  }

  /// بررسی اینکه آیا این کارت در میان برگ‌های دیده‌نشده قوی‌ترین کارت خال خودش است
  bool isMasterCard(PlayingCard card) {
    return !unseenCards.any(
      (u) => u.suit == card.suit && u.strength > card.strength,
    );
  }
}
