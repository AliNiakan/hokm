import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/models/trick.dart';

/// قوانین خالص و مستقل از رابط کاربری برای بازی حکم ایرانی
abstract final class HokmRules {
  static const int cardsPerPlayer = 13;
  static const int initialDealForHakem = 5;
  static const int tricksToWinRound = 7;
  static const int defaultTargetScore = 7;

  /// تعیین برگ‌های مجاز برای بازی در نوبت فعلی
  static List<PlayingCard> getLegalMoves({
    required List<PlayingCard> hand,
    required Trick currentTrick,
  }) {
    if (hand.isEmpty) return const [];
    final leadSuit = currentTrick.leadSuit;
    if (leadSuit == null) {
      return List<PlayingCard>.from(hand);
    }
    final matchingSuit = hand.where((c) => c.suit == leadSuit).toList();
    if (matchingSuit.isNotEmpty) {
      return matchingSuit;
    }
    return List<PlayingCard>.from(hand);
  }

  /// بررسی قانونی بودن یک حرکت
  static bool isMoveLegal({
    required PlayingCard card,
    required List<PlayingCard> hand,
    required Trick currentTrick,
  }) {
    if (!hand.contains(card)) return false;
    final leadSuit = currentTrick.leadSuit;
    if (leadSuit == null) return true;
    if (card.suit == leadSuit) return true;
    return !hand.any((c) => c.suit == leadSuit);
  }

  /// مقایسه دو برگ در زمینه یک دور با توجه به خال زمینه و خال حکم
  /// خروجی مثبت یعنی `challenger` از `currentBest` قوی‌تر است.
  static bool doesCardBeat({
    required PlayingCard challenger,
    required PlayingCard currentBest,
    required Suit leadSuit,
    required Suit trumpSuit,
  }) {
    final challengerIsTrump = challenger.suit == trumpSuit;
    final bestIsTrump = currentBest.suit == trumpSuit;

    if (challengerIsTrump && !bestIsTrump) return true;
    if (!challengerIsTrump && bestIsTrump) return false;
    if (challengerIsTrump && bestIsTrump) {
      return challenger.strength > currentBest.strength;
    }

    final challengerFollows = challenger.suit == leadSuit;
    final bestFollows = currentBest.suit == leadSuit;

    if (challengerFollows && !bestFollows) return true;
    if (!challengerFollows && bestFollows) return false;
    if (challengerFollows && bestFollows) {
      return challenger.strength > currentBest.strength;
    }

    return false;
  }

  /// مشخص کردن برنده فعلی یک دور (چه کامل باشد چه نیمه‌تمام)
  static PlayedCard determineLeadingPlay({
    required Trick trick,
    required Suit trumpSuit,
  }) {
    if (trick.plays.isEmpty) {
      throw StateError('نمی‌توان برنده دور خالی را تعیین کرد.');
    }
    final leadSuit = trick.leadSuit!;
    var best = trick.plays.first;
    for (var i = 1; i < trick.plays.length; i++) {
      final candidate = trick.plays[i];
      if (doesCardBeat(
        challenger: candidate.card,
        currentBest: best.card,
        leadSuit: leadSuit,
        trumpSuit: trumpSuit,
      )) {
        best = candidate;
      }
    }
    return best;
  }

  /// تعیین برنده نهایی یک دور ۴ برگی
  static PlayerSeat determineTrickWinner({
    required Trick trick,
    required Suit trumpSuit,
  }) {
    if (!trick.isComplete) {
      throw StateError('دور هنوز ۴ برگ کامل ندارد.');
    }
    return determineLeadingPlay(trick: trick, trumpSuit: trumpSuit).seat;
  }

  /// محاسبه امتیاز یک دست بر اساس قوانین اصیل حکم (کت و حاکم کت)
  static ({int points, bool isKot, bool isHakemKot}) calculateRoundPoints({
    required Team winningTeam,
    required Team hakemTeam,
    required int winningTeamTricks,
    required int losingTeamTricks,
  }) {
    final isKot = losingTeamTricks == 0 && winningTeamTricks >= tricksToWinRound;
    if (isKot) {
      final isHakemKot = winningTeam != hakemTeam;
      return (
        points: isHakemKot ? 3 : 2,
        isKot: true,
        isHakemKot: isHakemKot,
      );
    }
    return (points: 1, isKot: false, isHakemKot: false);
  }

  /// تعیین حاکم دست بعدی:
  /// اگر تیم حاکم برنده شود، حاکم عوض نمی‌شود؛
  /// در غیر این صورت بازیکن سمت راست (نفر بعدی) حاکم می‌شود.
  static PlayerSeat determineNextHakem({
    required PlayerSeat currentHakem,
    required Team winningTeam,
  }) {
    if (winningTeam == currentHakem.team) {
      return currentHakem;
    }
    return currentHakem.next;
  }
}
