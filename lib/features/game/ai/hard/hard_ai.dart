import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/ai/shared/hokm_ai.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// هوش مصنوعی سطح سخت:
/// شمارش کامل برگ‌های بازی‌شده و دیده‌نشده، تشخیص خال‌های خالی حریفان و یار،
/// حفظ استراتژیک حکم، محافظت از دست برنده یار و تطبیق با امتیاز فعلی بازی.
class HardAi implements HokmAi {
  @override
  Suit chooseTrump(List<PlayingCard> initialFiveCards) {
    final scores = <Suit, double>{};
    for (final suit in Suit.values) {
      final cards = initialFiveCards.where((c) => c.suit == suit).toList();
      if (cards.isEmpty) {
        scores[suit] = 0;
        continue;
      }
      var score = cards.length * 16.0;
      final strengths = cards.map((c) => c.strength).toList()..sort();
      for (final s in strengths) {
        score += s * 1.1;
        if (s == 14) score += 11;
        if (s == 13) score += 6;
        if (s == 12) score += 3;
      }
      // پاداش برای داشتن جفت‌های بالای متصل (مثلاً آس+شاه)
      if (strengths.contains(14) && strengths.contains(13)) score += 6;
      if (strengths.contains(13) && strengths.contains(12)) score += 3;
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
      return _chooseStrategicLead(observation, legal);
    }
    return _chooseStrategicFollow(observation, legal, leadSuit);
  }

  PlayingCard _chooseStrategicLead(AiObservation obs, List<PlayingCard> legal) {
    final voids = obs.inferVoidSuits();
    final unseen = obs.unseenCards;
    final unseenTrumps = unseen.where((c) => c.suit == obs.trumpSuit).toList();
    final myTrumps = legal.where((c) => c.suit == obs.trumpSuit).toList();
    final enemies = PlayerSeat.values.where((s) => s.team != obs.myTeam).toList();
    final partner = obs.selfSeat.partner;

    // ۱. اگر حاکم یا دستِ قوی با حکم‌های برتر داریم، کشیدن حکم برای خنثی کردن بریدن حریفان
    final enemiesStillHaveTrumps =
        enemies.any((e) => !voids[e]!.contains(obs.trumpSuit));
    if (unseenTrumps.isNotEmpty &&
        enemiesStillHaveTrumps &&
        myTrumps.length >= 3 &&
        myTrumps.any((c) => obs.isMasterCard(c))) {
      final masterTrumps = myTrumps.where(obs.isMasterCard).toList()
        ..sort((a, b) => b.strength.compareTo(a.strength));
      return masterTrumps.first;
    }

    // ۲. نقد کردن کارت‌های مستر غیرحکم، به‌خصوص وقتی حریفان حکم ندارند یا در آن خال خالی نیستند
    final nonTrumpMasters = legal
        .where((c) => c.suit != obs.trumpSuit && obs.isMasterCard(c))
        .toList();
    if (nonTrumpMasters.isNotEmpty) {
      nonTrumpMasters.sort((a, b) {
        final aRisk = _trumpCutRisk(a.suit, obs.trumpSuit, enemies, voids, unseenTrumps.isNotEmpty);
        final bRisk = _trumpCutRisk(b.suit, obs.trumpSuit, enemies, voids, unseenTrumps.isNotEmpty);
        if (aRisk != bRisk) return aRisk.compareTo(bRisk);
        return b.strength.compareTo(a.strength);
      });
      final best = nonTrumpMasters.first;
      if (_trumpCutRisk(best.suit, obs.trumpSuit, enemies, voids, unseenTrumps.isNotEmpty) == 0 ||
          obs.myTricks >= 5) {
        return best;
      }
    }

    // ۳. اگر یارمان در خالی خالی است و احتمال دارد حکم ببرد، آن خال را برای یارمان بکشیم
    if (!voids[partner]!.contains(obs.trumpSuit) && unseenTrumps.isNotEmpty) {
      final partnerVoidSuits = legal
          .where((c) => c.suit != obs.trumpSuit && voids[partner]!.contains(c.suit))
          .toList();
      if (partnerVoidSuits.isNotEmpty) {
        partnerVoidSuits.sort((a, b) => a.strength.compareTo(b.strength));
        return partnerVoidSuits.first;
      }
    }

    // ۴. انتخاب امن‌ترین خال غیرحکم از میان خال‌هایی که کوتاه‌ترین تعداد را داریم (ساختن خال خالی برای بریدن)
    final nonTrumps = legal.where((c) => c.suit != obs.trumpSuit).toList();
    if (nonTrumps.isNotEmpty) {
      final counts = <Suit, int>{};
      for (final c in nonTrumps) {
        counts[c.suit] = (counts[c.suit] ?? 0) + 1;
      }
      nonTrumps.sort((a, b) {
        final aRisk = _trumpCutRisk(a.suit, obs.trumpSuit, enemies, voids, unseenTrumps.isNotEmpty);
        final bRisk = _trumpCutRisk(b.suit, obs.trumpSuit, enemies, voids, unseenTrumps.isNotEmpty);
        if (aRisk != bRisk) return aRisk.compareTo(bRisk);
        final countCmp = counts[a.suit]!.compareTo(counts[b.suit]!);
        if (countCmp != 0) return countCmp;
        return a.strength.compareTo(b.strength);
      });
      return nonTrumps.first;
    }

    // فقط حکم در دست مانده است
    final sorted = List<PlayingCard>.from(legal)
      ..sort((a, b) => a.strength.compareTo(b.strength));
    return sorted.first;
  }

  PlayingCard _chooseStrategicFollow(
    AiObservation obs,
    List<PlayingCard> legal,
    Suit leadSuit,
  ) {
    final currentBest = HokmRules.determineLeadingPlay(
      trick: obs.currentTrick,
      trumpSuit: obs.trumpSuit,
    );
    final partnerIsWinning = currentBest.seat.team == obs.myTeam;
    final playsCount = obs.currentTrick.plays.length;
    final isLast = playsCount == 3;
    final needToWinUrgently = obs.enemyTricks >= 5;

    // اگر نفر آخر هستیم و یارمان برنده است، بی‌چون‌وچرا برگ ارزان می‌اندازیم
    if (isLast && partnerIsWinning) {
      return _smartDiscard(obs, legal);
    }

    // اگر یارمان با برگ مستر یا حکم برنده است، روی دست یار نمی‌آییم
    if (partnerIsWinning &&
        (currentBest.card.suit == obs.trumpSuit ||
            obs.isMasterCard(currentBest.card) ||
            currentBest.card.strength >= 13)) {
      return _smartDiscard(obs, legal);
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

    if (winning.isEmpty) {
      return _smartDiscard(obs, legal);
    }

    // تفکیک برنده‌های غیرحکم و برنده‌های حکم
    final nonTrumpWins =
        winning.where((c) => c.suit != obs.trumpSuit).toList();
    final trumpWins = winning.where((c) => c.suit == obs.trumpSuit).toList();

    if (nonTrumpWins.isNotEmpty) {
      nonTrumpWins.sort((a, b) => a.strength.compareTo(b.strength));
      if (isLast) return nonTrumpWins.first;
      // اگر برگ مستر داریم و حریف ممکن است بالا بزند، با مستر ببریم
      final masters = nonTrumpWins.where(obs.isMasterCard).toList();
      if (masters.isNotEmpty && !partnerIsWinning) {
        return masters.last;
      }
      return nonTrumpWins.first;
    }

    // فقط با حکم می‌توانیم ببریم
    if (partnerIsWinning && !needToWinUrgently) {
      return _smartDiscard(obs, legal);
    }

    trumpWins.sort((a, b) => a.strength.compareTo(b.strength));
    return trumpWins.first;
  }

  /// رد کردن هوشمندانه برگ برای ساختن خال خالی (Void Creation) و حفظ برگ‌های مستر
  PlayingCard _smartDiscard(AiObservation obs, List<PlayingCard> legal) {
    final nonTrumps = legal.where((c) => c.suit != obs.trumpSuit).toList();
    final pool = nonTrumps.isNotEmpty ? nonTrumps : legal;

    final counts = <Suit, int>{};
    for (final c in pool) {
      counts[c.suit] = (counts[c.suit] ?? 0) + 1;
    }

    pool.sort((a, b) {
      // برگ‌های مستر را نگه می‌داریم
      final aMaster = obs.isMasterCard(a) ? 1 : 0;
      final bMaster = obs.isMasterCard(b) ? 1 : 0;
      if (aMaster != bMaster) return aMaster.compareTo(bMaster);

      // کارت‌های خیلی پایین را ترجیح می‌دهیم رد کنیم
      final aStrengthBucket = a.strength <= 9 ? 0 : (a.strength <= 11 ? 1 : 2);
      final bStrengthBucket = b.strength <= 9 ? 0 : (b.strength <= 11 ? 1 : 2);
      if (aStrengthBucket != bStrengthBucket) {
        return aStrengthBucket.compareTo(bStrengthBucket);
      }

      // در شرایط برابر، از خال کوتاه‌تر می‌اندازیم تا زودتر ببریم
      final countCmp = counts[a.suit]!.compareTo(counts[b.suit]!);
      if (countCmp != 0) return countCmp;

      return a.strength.compareTo(b.strength);
    });

    return pool.first;
  }

  int _trumpCutRisk(
    Suit suit,
    Suit trumpSuit,
    List<PlayerSeat> enemies,
    Map<PlayerSeat, Set<Suit>> voids,
    bool trumpsStillOut,
  ) {
    if (!trumpsStillOut) return 0;
    var risk = 0;
    for (final e in enemies) {
      if (voids[e]!.contains(suit) && !voids[e]!.contains(trumpSuit)) {
        risk += 1;
      }
    }
    return risk;
  }
}
