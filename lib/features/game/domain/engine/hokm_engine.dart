import 'dart:math';

import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/rank.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/models/trick.dart';
import 'package:hokm/features/game/domain/rules/deck_builder.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// موتور مستقل و تغییرناپذیر بازی حکم
class HokmEngine {
  HokmEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// تعیین منصفانه اولین حاکم با کشیدن آس (شبیه‌سازی روش سنتی حکم)
  PlayerSeat pickInitialHakem() {
    final deck = DeckBuilder.shuffle(DeckBuilder.createStandardDeck(), _random);
    for (var i = 0; i < deck.length; i++) {
      if (deck[i].rank == Rank.ace) {
        return PlayerSeat.fromIndex(i % 4);
      }
    }
    return PlayerSeat.south;
  }

  /// ساخت ۴ بازیکن پیش‌فرض
  List<Player> _createEmptyPlayers() => const [
        Player(
          seat: PlayerSeat.south,
          name: AppStrings.playerYou,
          isHuman: true,
          avatarIndex: 0,
          hand: [],
        ),
        Player(
          seat: PlayerSeat.east,
          name: AppStrings.playerRight,
          isHuman: false,
          avatarIndex: 1,
          hand: [],
        ),
        Player(
          seat: PlayerSeat.north,
          name: AppStrings.playerPartner,
          isHuman: false,
          avatarIndex: 2,
          hand: [],
        ),
        Player(
          seat: PlayerSeat.west,
          name: AppStrings.playerLeft,
          isHuman: false,
          avatarIndex: 3,
          hand: [],
        ),
      ];

  /// شروع یک مسابقه کاملاً جدید
  GameState startNewMatch({
    required AiDifficulty difficulty,
    int targetScore = HokmRules.defaultTargetScore,
    PlayerSeat? initialHakem,
  }) {
    final hakem = initialHakem ?? pickInitialHakem();
    return _startRound(
      difficulty: difficulty,
      hakem: hakem,
      roundNumber: 1,
      teamAScore: 0,
      teamBScore: 0,
      targetScore: targetScore,
    );
  }

  /// شروع دست بعدی با حفظ امتیازها و حاکم جدید
  GameState startNextRound(GameState previousState) {
    final nextHakem = previousState.lastRoundResult?.nextHakem ??
        previousState.hakem;
    return _startRound(
      difficulty: previousState.difficulty,
      hakem: nextHakem,
      roundNumber: previousState.roundNumber + 1,
      teamAScore: previousState.teamAScore,
      teamBScore: previousState.teamBScore,
      targetScore: previousState.targetScore,
    );
  }

  GameState _startRound({
    required AiDifficulty difficulty,
    required PlayerSeat hakem,
    required int roundNumber,
    required int teamAScore,
    required int teamBScore,
    required int targetScore,
  }) {
    final shuffled =
        DeckBuilder.shuffle(DeckBuilder.createStandardDeck(), _random);

    // پخش اولیه ۵ برگ به هر بازیکن (مطابق قانون اصیل حکم برای انتخاب حکم توسط حاکم)
    final basePlayers = _createEmptyPlayers();
    final updatedPlayers = <Player>[];
    for (var i = 0; i < 4; i++) {
      final start = i * HokmRules.initialDealForHakem;
      final end = start + HokmRules.initialDealForHakem;
      final initialCards = DeckBuilder.sortHand(shuffled.sublist(start, end));
      updatedPlayers.add(basePlayers[i].copyWith(hand: initialCards));
    }
    final remaining = shuffled.sublist(4 * HokmRules.initialDealForHakem);

    return GameState(
      difficulty: difficulty,
      phase: GamePhase.selectingTrump,
      players: updatedPlayers,
      hakem: hakem,
      currentTurn: hakem,
      trumpSuit: null,
      currentTrick: Trick(leader: hakem, plays: const []),
      completedTricks: const [],
      remainingDeck: remaining,
      teamATricks: 0,
      teamBTricks: 0,
      teamAScore: teamAScore,
      teamBScore: teamBScore,
      roundNumber: roundNumber,
      targetScore: targetScore,
      statusMessage: hakem == PlayerSeat.south
          ? AppStrings.selectTrumpPrompt
          : AppStrings.waitingForTrump,
    );
  }

  /// انتخاب خال حکم توسط حاکم و پخش ۸ برگ باقی‌مانده به هر بازیکن
  GameState selectTrump({
    required GameState state,
    required Suit trumpSuit,
  }) {
    if (state.phase != GamePhase.selectingTrump) {
      throw StateError('در این مرحله نمی‌توان خال حکم را انتخاب کرد.');
    }

    final remaining = List<PlayingCard>.from(state.remainingDeck);
    final updatedPlayers = <Player>[];
    var cursor = 0;
    const extraPerPlayer =
        HokmRules.cardsPerPlayer - HokmRules.initialDealForHakem; // 8

    for (final player in state.players) {
      final extra = remaining.sublist(cursor, cursor + extraPerPlayer);
      cursor += extraPerPlayer;
      final fullHand = DeckBuilder.sortHand(
        [...player.hand, ...extra],
        trumpSuit: trumpSuit,
      );
      updatedPlayers.add(player.copyWith(hand: fullHand));
    }

    return state.copyWith(
      phase: GamePhase.playing,
      players: updatedPlayers,
      trumpSuit: trumpSuit,
      currentTurn: state.hakem,
      currentTrick: Trick(leader: state.hakem, plays: const []),
      remainingDeck: const [],
      clearHint: true,
      clearStatusMessage: true,
    );
  }

  /// بازی کردن یک برگ توسط بازیکن فعلی
  GameState playCard({
    required GameState state,
    required PlayerSeat seat,
    required PlayingCard card,
  }) {
    if (state.phase != GamePhase.playing) {
      throw StateError('در حال حاضر نمی‌توان برگی بازی کرد.');
    }
    if (state.currentTurn != seat) {
      throw StateError('نوبت این بازیکن نیست.');
    }
    final trump = state.trumpSuit;
    if (trump == null) {
      throw StateError('خال حکم هنوز انتخاب نشده است.');
    }

    final player = state.playerAt(seat);
    if (!HokmRules.isMoveLegal(
      card: card,
      hand: player.hand,
      currentTrick: state.currentTrick,
    )) {
      throw ArgumentError('حرکت غیرقانونی: باید خال زمین بازی شود.');
    }

    final newHand = List<PlayingCard>.from(player.hand)..remove(card);
    final updatedPlayers = List<Player>.from(state.players);
    updatedPlayers[seat.indexValue] = player.copyWith(hand: newHand);

    final updatedPlays = [
      ...state.currentTrick.plays,
      PlayedCard(seat: seat, card: card),
    ];
    final updatedTrick = state.currentTrick.copyWith(plays: updatedPlays);

    if (updatedTrick.isComplete) {
      final winner = HokmRules.determineTrickWinner(
        trick: updatedTrick,
        trumpSuit: trump,
      );
      final completedTrick = updatedTrick.copyWith(winner: winner);
      final newTeamATricks =
          state.teamATricks + (winner.team == Team.teamA ? 1 : 0);
      final newTeamBTricks =
          state.teamBTricks + (winner.team == Team.teamB ? 1 : 0);

      return state.copyWith(
        phase: GamePhase.trickComplete,
        players: updatedPlayers,
        currentTrick: completedTrick,
        teamATricks: newTeamATricks,
        teamBTricks: newTeamBTricks,
        clearHint: true,
        clearStatusMessage: true,
      );
    }

    return state.copyWith(
      phase: GamePhase.playing,
      players: updatedPlayers,
      currentTrick: updatedTrick,
      currentTurn: seat.next,
      clearHint: true,
      clearStatusMessage: true,
    );
  }

  /// بستن دور تکمیل‌شده و رفتن به دور بعدی، پایان دست یا پایان بازی
  GameState finalizeTrick(GameState state) {
    if (state.phase != GamePhase.trickComplete) {
      return state;
    }
    final winner = state.currentTrick.winner;
    if (winner == null) {
      throw StateError('برنده دور مشخص نیست.');
    }

    final completedTricks = [...state.completedTricks, state.currentTrick];

    final teamAWonRound = state.teamATricks >= HokmRules.tricksToWinRound;
    final teamBWonRound = state.teamBTricks >= HokmRules.tricksToWinRound;

    if (teamAWonRound || teamBWonRound) {
      final winningTeam = teamAWonRound ? Team.teamA : Team.teamB;
      final winningTricks =
          teamAWonRound ? state.teamATricks : state.teamBTricks;
      final losingTricks =
          teamAWonRound ? state.teamBTricks : state.teamATricks;

      final scoring = HokmRules.calculateRoundPoints(
        winningTeam: winningTeam,
        hakemTeam: state.hakem.team,
        winningTeamTricks: winningTricks,
        losingTeamTricks: losingTricks,
      );

      final newTeamAScore =
          state.teamAScore + (winningTeam == Team.teamA ? scoring.points : 0);
      final newTeamBScore =
          state.teamBScore + (winningTeam == Team.teamB ? scoring.points : 0);

      final nextHakem = HokmRules.determineNextHakem(
        currentHakem: state.hakem,
        winningTeam: winningTeam,
      );

      final roundResult = RoundResult(
        roundNumber: state.roundNumber,
        winningTeam: winningTeam,
        teamATricks: state.teamATricks,
        teamBTricks: state.teamBTricks,
        pointsAwarded: scoring.points,
        isKot: scoring.isKot,
        isHakemKot: scoring.isHakemKot,
        nextHakem: nextHakem,
      );

      final matchOver =
          newTeamAScore >= state.targetScore || newTeamBScore >= state.targetScore;

      return state.copyWith(
        phase: matchOver ? GamePhase.matchComplete : GamePhase.roundComplete,
        completedTricks: completedTricks,
        currentTrick: Trick(leader: winner, plays: const []),
        teamAScore: newTeamAScore,
        teamBScore: newTeamBScore,
        lastRoundResult: roundResult,
        winningTeam: matchOver ? winningTeam : null,
        clearWinningTeam: !matchOver,
        clearHint: true,
      );
    }

    return state.copyWith(
      phase: GamePhase.playing,
      completedTricks: completedTricks,
      currentTrick: Trick(leader: winner, plays: const []),
      currentTurn: winner,
      clearHint: true,
    );
  }
}
