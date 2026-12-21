import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hokm/features/game/domain/engine/hokm_engine.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/rank.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/models/trick.dart';
import 'package:hokm/features/game/domain/rules/deck_builder.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

void main() {
  group('ساخت و پخش دسته کارت', () {
    test('دسته استاندارد دارای ۵۲ کارت منحصربه‌فرد است', () {
      final deck = DeckBuilder.createStandardDeck();
      expect(deck.length, 52);
      expect(deck.toSet().length, 52);
    });

    test('بُر زدن هیچ برگی را حذف یا تکرار نمی‌کند', () {
      final original = DeckBuilder.createStandardDeck();
      final shuffled = DeckBuilder.shuffle(original, Random(123));
      expect(shuffled.length, 52);
      expect(shuffled.toSet(), original.toSet());
    });

    test('هر بازیکن پس از انتخاب حکم دقیقاً ۱۳ برگ دارد', () {
      final engine = HokmEngine(random: Random(7));
      var state = engine.startNewMatch(
        difficulty: AiDifficulty.normal,
        initialHakem: PlayerSeat.south,
      );
      expect(state.players.every((p) => p.hand.length == 5), isTrue);

      state = engine.selectTrump(state: state, trumpSuit: Suit.hearts);
      expect(state.players.every((p) => p.hand.length == 13), isTrue);

      final allCards = state.players.expand((p) => p.hand).toList();
      expect(allCards.length, 52);
      expect(allCards.toSet().length, 52);
    });
  });

  group('قانون خال زمین و حرکت‌های مجاز', () {
    test('وقتی بازیکن از خال زمین دارد باید همان خال را بازی کند', () {
      final hand = [
        PlayingCard(suit: Suit.hearts, rank: Rank.two),
        PlayingCard(suit: Suit.spades, rank: Rank.ace),
      ];
      final trick = Trick(
        leader: PlayerSeat.east,
        plays: [
          PlayedCard(
            seat: PlayerSeat.east,
            card: PlayingCard(suit: Suit.hearts, rank: Rank.king),
          ),
        ],
      );

      final legal = HokmRules.getLegalMoves(hand: hand, currentTrick: trick);
      expect(legal, [PlayingCard(suit: Suit.hearts, rank: Rank.two)]);
      expect(
        HokmRules.isMoveLegal(
          card: PlayingCard(suit: Suit.spades, rank: Rank.ace),
          hand: hand,
          currentTrick: trick,
        ),
        isFalse,
      );
    });

    test('وقتی بازیکن از خال زمین ندارد می‌تواند هر برگی بازی کند', () {
      final hand = [
        PlayingCard(suit: Suit.clubs, rank: Rank.five),
        PlayingCard(suit: Suit.spades, rank: Rank.two),
      ];
      final trick = Trick(
        leader: PlayerSeat.east,
        plays: [
          PlayedCard(
            seat: PlayerSeat.east,
            card: PlayingCard(suit: Suit.hearts, rank: Rank.ace),
          ),
        ],
      );
      final legal = HokmRules.getLegalMoves(hand: hand, currentTrick: trick);
      expect(legal.length, 2);
    });
  });

  group('تعیین برنده دور و امتیازدهی', () {
    test('کوچک‌ترین حکم آس خال زمینه را می‌برد', () {
      final trick = Trick(
        leader: PlayerSeat.south,
        plays: [
          PlayedCard(
            seat: PlayerSeat.south,
            card: PlayingCard(suit: Suit.diamonds, rank: Rank.ace),
          ),
          PlayedCard(
            seat: PlayerSeat.east,
            card: PlayingCard(suit: Suit.spades, rank: Rank.two),
          ),
          PlayedCard(
            seat: PlayerSeat.north,
            card: PlayingCard(suit: Suit.diamonds, rank: Rank.king),
          ),
          PlayedCard(
            seat: PlayerSeat.west,
            card: PlayingCard(suit: Suit.clubs, rank: Rank.ace),
          ),
        ],
      );
      expect(
        HokmRules.determineTrickWinner(trick: trick, trumpSuit: Suit.spades),
        PlayerSeat.east,
      );
    });

    test('محاسبه صحیح کت و حاکم کت', () {
      final normal = HokmRules.calculateRoundPoints(
        winningTeam: Team.teamA,
        hakemTeam: Team.teamA,
        winningTeamTricks: 7,
        losingTeamTricks: 3,
      );
      expect(normal.points, 1);
      expect(normal.isKot, isFalse);

      final kot = HokmRules.calculateRoundPoints(
        winningTeam: Team.teamA,
        hakemTeam: Team.teamA,
        winningTeamTricks: 7,
        losingTeamTricks: 0,
      );
      expect(kot.points, 2);
      expect(kot.isKot, isTrue);
      expect(kot.isHakemKot, isFalse);

      final hakemKot = HokmRules.calculateRoundPoints(
        winningTeam: Team.teamB,
        hakemTeam: Team.teamA,
        winningTeamTricks: 7,
        losingTeamTricks: 0,
      );
      expect(hakemKot.points, 3);
      expect(hakemKot.isKot, isTrue);
      expect(hakemKot.isHakemKot, isTrue);
    });

    test('تغییر حاکم تنها در صورت باخت تیم حاکم', () {
      expect(
        HokmRules.determineNextHakem(
          currentHakem: PlayerSeat.south,
          winningTeam: Team.teamA,
        ),
        PlayerSeat.south,
      );
      expect(
        HokmRules.determineNextHakem(
          currentHakem: PlayerSeat.south,
          winningTeam: Team.teamB,
        ),
        PlayerSeat.east,
      );
    });
  });

  group('شبیه‌سازی مسابقه کامل', () {
    test('موتور می‌تواند یک مسابقه کامل را بدون خطا به پایان برساند', () {
      final engine = HokmEngine(random: Random(99));
      var state = engine.startNewMatch(
        difficulty: AiDifficulty.normal,
        targetScore: 3,
      );

      var safety = 0;
      while (state.phase != GamePhase.matchComplete) {
        safety++;
        expect(safety, lessThan(2000));
        switch (state.phase) {
          case GamePhase.selectingTrump:
            state = engine.selectTrump(state: state, trumpSuit: Suit.spades);
          case GamePhase.playing:
            final hand = state.playerAt(state.currentTurn).hand;
            final legal = HokmRules.getLegalMoves(
              hand: hand,
              currentTrick: state.currentTrick,
            );
            state = engine.playCard(
              state: state,
              seat: state.currentTurn,
              card: legal.first,
            );
          case GamePhase.trickComplete:
            state = engine.finalizeTrick(state);
          case GamePhase.roundComplete:
            state = engine.startNextRound(state);
          case GamePhase.matchComplete:
            break;
        }
      }

      expect(state.winningTeam, isNotNull);
      expect(
        state.teamAScore >= 3 || state.teamBScore >= 3,
        isTrue,
      );
    });
  });
}
