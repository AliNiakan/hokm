import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/ai/shared/hokm_ai.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// هوش مصنوعی سطح معمولی:
/// برگ‌های بازی‌شده را دنبال می‌کند، خالی بودن خال‌ها را تشخیص می‌دهد
/// و همکاری پایه‌ای با یار خود انجام می‌دهد.
class NormalAi implements HokmAi {
  @override
  Suit chooseTrump(List<PlayingCard> initialFiveCards) {
    final scores = <Suit, double>{};
    for (final suit in Suit.values) {
      final cards = initialFiveCards.where((c) => c.suit == suit).toList();
      if (cards.isEmpty) {
        scores[suit] = 0;
        continue;
      }
      var score = cards.length * 12.0;
      for (final c in cards) {
        score += c.strength;
        if (c.strength == 14) score += 8;
        if (c.strength == 13) score += 4;
      }
      scores[suit] = score;
    }
    return scores.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  @override
  PlayingCard chooseCard(AiObservation observation) {
    final legal = observation.legalMoves;
    if (legal.length == 1) return legal.first;

    final leadSuit = observation.currentTrick.leadSuit;
    if (leadSuit == null) {
      return _chooseLead(observation, legal);
    }
    return _chooseFollow(observation, legal, leadSuit);
  }

  PlayingCard _chooseLead(AiObservation obs, List<PlayingCard> legal) {
    // اگر کارت حکم قوی داریم یا کارت مستر غیرحکم داریم، آن را شروع کنیم
    final nonTrumpMasters = legal
        .where((c) => c.suit != obs.trumpSuit && obs.isMasterCard(c))
        .toList();
    if (nonTrumpMasters.isNotEmpty) {
      nonTrumpMasters.sort((a, b) => b.strength.compareTo(a.strength));
      return nonTrumpMasters.first;
    }

    // شروع از خالی که کمترین کارت در آن نداریم یا بالاترین غیرحکم
    final nonTrumps = legal.where((c) => c.suit != obs.trumpSuit).toList();
    if (nonTrumps.isNotEmpty) {
      nonTrumps.sort((a, b) => a.strength.compareTo(b.strength));
      return nonTrumps.first;
    }

    final sorted = List<PlayingCard>.from(legal)
      ..sort((a, b) => b.strength.compareTo(a.strength));
    return sorted.first;
  }

  PlayingCard _chooseFollow(
    AiObservation obs,
    List<PlayingCard> legal,
    Suit leadSuit,
  ) {
    final currentBest = HokmRules.determineLeadingPlay(
      trick: obs.currentTrick,
      trumpSuit: obs.trumpSuit,
    );
    final partnerIsWinning = currentBest.seat.team == obs.myTeam;
    final isLastToPlay = obs.currentTrick.plays.length == 3;

    // اگر یارمان فعلاً برنده است، برگ کوچک بیندازیم تا برگ‌های قوی حفظ شوند
    if (partnerIsWinning && (isLastToPlay || currentBest.card.strength >= 12 || currentBest.card.suit == obs.trumpSuit)) {
      return _lowestSafeDiscard(obs, legal);
    }

    final winning = legal
        .where(
          (c) => HokmRules.doesCardBeat(
            challenger: c,
            currentBest: currentBest.card,
            leadSuit: leadSuit,
            trumpSuit: obs.trumpSuit,
          ),
        )
        .toList();

    if (winning.isNotEmpty) {
      // برنده شدن با کوچک‌ترین کارت ممکن (به‌ویژه ترجیح غیرحکم بر حکم)
      winning.sort((a, b) {
        final aIsTrump = a.suit == obs.trumpSuit ? 1 : 0;
        final bIsTrump = b.suit == obs.trumpSuit ? 1 : 0;
        if (aIsTrump != bIsTrump) return aIsTrump.compareTo(bIsTrump);
        return a.strength.compareTo(b.strength);
      });
      return winning.first;
    }

    return _lowestSafeDiscard(obs, legal);
  }

  PlayingCard _lowestSafeDiscard(AiObservation obs, List<PlayingCard> legal) {
    final nonTrumps = legal.where((c) => c.suit != obs.trumpSuit).toList();
    final pool = nonTrumps.isNotEmpty ? nonTrumps : legal;
    pool.sort((a, b) => a.strength.compareTo(b.strength));
    return pool.first;
  }
}
