import 'dart:math';

import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/ai/shared/hokm_ai.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// هوش مصنوعی سطح آسان:
/// قوانین را کاملاً رعایت می‌کند، ارزیابی پایه دارد و گاهی تصمیم‌های ساده‌تری می‌گیرد.
class EasyAi implements HokmAi {
  EasyAi({Random? random}) : _random = random ?? Random();

  final Random _random;

  @override
  Suit chooseTrump(List<PlayingCard> initialFiveCards) {
    final scores = <Suit, int>{};
    for (final suit in Suit.values) {
      final cards = initialFiveCards.where((c) => c.suit == suit);
      scores[suit] = cards.fold(0, (sum, c) => sum + c.strength);
    }
    return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  PlayingCard chooseCard(AiObservation observation) {
    final legal = observation.legalMoves;
    if (legal.length == 1) return legal.first;

    // اشتباه استراتژیک گهگاهی (۳۰٪) برای ایجاد سطح مناسب تازه‌کاران
    if (_random.nextDouble() < 0.30) {
      return legal[_random.nextInt(legal.length)];
    }

    final leadSuit = observation.currentTrick.leadSuit;
    if (leadSuit == null) {
      // شروع دور: ترجیح دادن یک کارت متوسط رو به بالا
      final sorted = List<PlayingCard>.from(legal)
        ..sort((a, b) => b.strength.compareTo(a.strength));
      return sorted.first;
    }

    final currentBest = HokmRules.determineLeadingPlay(
      trick: observation.currentTrick,
      trumpSuit: observation.trumpSuit,
    );

    // تلاش ساده برای بردن دور بدون تحلیل عمیق یار
    final winning = legal
        .where(
          (c) => HokmRules.doesCardBeat(
            challenger: c,
            currentBest: currentBest.card,
            leadSuit: leadSuit,
            trumpSuit: observation.trumpSuit,
          ),
        )
        .toList();

    if (winning.isNotEmpty) {
      winning.sort((a, b) => a.strength.compareTo(b.strength));
      return winning.first;
    }

    // انداختن کوچک‌ترین برگ
    final sorted = List<PlayingCard>.from(legal)
      ..sort((a, b) => a.strength.compareTo(b.strength));
    return sorted.first;
  }
}
