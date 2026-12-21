import 'dart:math';

import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/rank.dart';
import 'package:hokm/features/game/domain/models/suit.dart';

/// ساخت و بُر زدن کاملاً منصفانه دسته ۵۲ برگی استاندارد
abstract final class DeckBuilder {
  /// ایجاد یک دسته ۵۲ برگی مرتب بدون تکرار
  static List<PlayingCard> createStandardDeck() {
    final deck = <PlayingCard>[];
    for (final suit in Suit.values) {
      for (final rank in Rank.values) {
        deck.add(PlayingCard(suit: suit, rank: rank));
      }
    }
    return deck;
  }

  /// بُر زدن با الگوریتم استاندارد Fisher-Yates
  /// برای تمام سطوح دشواری هوش مصنوعی دقیقاً همین الگوریتم منصفانه استفاده می‌شود.
  static List<PlayingCard> shuffle(List<PlayingCard> deck, [Random? random]) {
    final rng = random ?? Random();
    final copy = List<PlayingCard>.from(deck);
    for (var i = copy.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final temp = copy[i];
      copy[i] = copy[j];
      copy[j] = temp;
    }
    return copy;
  }

  /// مرتب‌سازی دست بازیکن بر اساس خال و سپس قدرت برگ (نزولی)
  static List<PlayingCard> sortHand(List<PlayingCard> hand, {Suit? trumpSuit}) {
    final sorted = List<PlayingCard>.from(hand);
    sorted.sort((a, b) {
      final aOrder = _suitOrder(a.suit, trumpSuit);
      final bOrder = _suitOrder(b.suit, trumpSuit);
      if (aOrder != bOrder) return aOrder.compareTo(bOrder);
      return b.strength.compareTo(a.strength);
    });
    return sorted;
  }

  static int _suitOrder(Suit suit, Suit? trumpSuit) {
    if (trumpSuit != null && suit == trumpSuit) return -1;
    switch (suit) {
      case Suit.spades:
        return 0;
      case Suit.hearts:
        return 1;
      case Suit.clubs:
        return 2;
      case Suit.diamonds:
        return 3;
    }
  }
}
