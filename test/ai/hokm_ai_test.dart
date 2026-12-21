import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hokm/features/game/ai/easy/easy_ai.dart';
import 'package:hokm/features/game/ai/hard/hard_ai.dart';
import 'package:hokm/features/game/ai/normal/normal_ai.dart';
import 'package:hokm/features/game/ai/shared/ai_factory.dart';
import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/ai/shared/hokm_ai.dart';
import 'package:hokm/features/game/domain/engine/hokm_engine.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

void main() {
  test('تمام سطوح هوش مصنوعی همیشه حرکت قانونی برمی‌گردانند', () {
    final engine = HokmEngine(random: Random(2026));
    for (final difficulty in AiDifficulty.values) {
      var state = engine.startNewMatch(
        difficulty: difficulty,
        targetScore: 2,
      );
      final ai = AiFactory.create(difficulty);

      while (state.phase != GamePhase.matchComplete) {
        switch (state.phase) {
          case GamePhase.selectingTrump:
            final chosen = ai.chooseTrump(state.playerAt(state.hakem).hand);
            state = engine.selectTrump(state: state, trumpSuit: chosen);
          case GamePhase.playing:
            final seat = state.currentTurn;
            final obs = AiObservation.fromGameState(state: state, seat: seat);
            final card = ai.chooseCard(obs);
            expect(
              HokmRules.isMoveLegal(
                card: card,
                hand: state.playerAt(seat).hand,
                currentTrick: state.currentTrick,
              ),
              isTrue,
            );
            state = engine.playCard(state: state, seat: seat, card: card);
          case GamePhase.trickComplete:
            state = engine.finalizeTrick(state);
          case GamePhase.roundComplete:
            state = engine.startNextRound(state);
          case GamePhase.matchComplete:
            break;
        }
      }
      expect(state.winningTeam, isNotNull);
    }
  });

  test('هوش مصنوعی سخت در رقابت مستقیم عملکرد قوی‌تری از سطح آسان دارد', () {
    final engine = HokmEngine(random: Random(77));
    final hardAi = HardAi();
    final easyAi = EasyAi(random: Random(19));

    var hardWins = 0;
    const totalMatches = 30;

    for (var i = 0; i < totalMatches; i++) {
      var state = engine.startNewMatch(
        difficulty: AiDifficulty.hard,
        targetScore: 3,
      );
      while (state.phase != GamePhase.matchComplete) {
        switch (state.phase) {
          case GamePhase.selectingTrump:
            final ai = state.hakem.team == Team.teamA ? hardAi : easyAi;
            final suit = ai.chooseTrump(state.playerAt(state.hakem).hand);
            state = engine.selectTrump(state: state, trumpSuit: suit);
          case GamePhase.playing:
            final seat = state.currentTurn;
            final HokmAi ai = seat.team == Team.teamA ? hardAi : easyAi;
            final obs = AiObservation.fromGameState(state: state, seat: seat);
            final card = ai.chooseCard(obs);
            state = engine.playCard(state: state, seat: seat, card: card);
          case GamePhase.trickComplete:
            state = engine.finalizeTrick(state);
          case GamePhase.roundComplete:
            state = engine.startNextRound(state);
          case GamePhase.matchComplete:
            break;
        }
      }
      if (state.winningTeam == Team.teamA) {
        hardWins++;
      }
    }

    // هوش مصنوعی سخت بدون هیچ تقلبی باید دست‌کم نیمی از رقابت‌ها را ببرد
    expect(hardWins, greaterThanOrEqualTo(totalMatches ~/ 2));
  });

  test('NormalAi همیشه یکی از برگ‌های دست را برای حکم انتخاب می‌کند', () {
    final engine = HokmEngine(random: Random(11));
    final state = engine.startNewMatch(difficulty: AiDifficulty.normal);
    final suit = NormalAi().chooseTrump(state.playerAt(state.hakem).hand);
    expect(suit, isNotNull);
  });
}
