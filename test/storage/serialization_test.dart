import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hokm/core/storage/app_settings.dart';
import 'package:hokm/core/storage/match_stats.dart';
import 'package:hokm/features/game/domain/engine/hokm_engine.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/presentation/widgets/card_widget.dart';

void main() {
  test('سریال‌سازی و بازیابی GameState تمام اطلاعات را حفظ می‌کند', () {
    final engine = HokmEngine(random: Random(55));
    var state = engine.startNewMatch(
      difficulty: AiDifficulty.hard,
      initialHakem: PlayerSeat.north,
    );
    state = engine.selectTrump(state: state, trumpSuit: Suit.clubs);

    final encoded = jsonEncode(state.toJson());
    final restored = GameState.fromJson(
      jsonDecode(encoded) as Map<String, dynamic>,
    );

    expect(restored.difficulty, state.difficulty);
    expect(restored.phase, state.phase);
    expect(restored.hakem, state.hakem);
    expect(restored.trumpSuit, state.trumpSuit);
    expect(restored.teamAScore, state.teamAScore);
    expect(restored.teamBScore, state.teamBScore);
    expect(restored.players.length, 4);
    for (var i = 0; i < 4; i++) {
      expect(restored.players[i].hand, state.players[i].hand);
    }
  });

  test('سریال‌سازی و بازیابی تنظیمات و آمار صحیح است', () {
    const settings = AppSettings(
      soundEnabled: false,
      musicEnabled: true,
      animationSpeed: AnimationSpeed.fast,
      reduceAnimations: true,
      cardBackStyle: CardBackStyle.burgundy,
    );
    final restoredSettings = AppSettings.fromJson(
      jsonDecode(jsonEncode(settings.toJson())) as Map<String, dynamic>,
    );
    expect(restoredSettings.soundEnabled, isFalse);
    expect(restoredSettings.animationSpeed, AnimationSpeed.fast);
    expect(restoredSettings.cardBackStyle, CardBackStyle.burgundy);

    final stats = const MatchStats()
        .recordRound(wonRound: true, scoredKot: true)
        .recordMatchEnd(
          won: true,
          difficulty: AiDifficulty.hard,
          teamAScore: 7,
          teamBScore: 3,
        );
    final restoredStats = MatchStats.fromJson(
      jsonDecode(jsonEncode(stats.toJson())) as Map<String, dynamic>,
    );
    expect(restoredStats.gamesPlayed, 1);
    expect(restoredStats.gamesWon, 1);
    expect(restoredStats.kotsScored, 1);
    expect(restoredStats.history.length, 1);
  });
}
