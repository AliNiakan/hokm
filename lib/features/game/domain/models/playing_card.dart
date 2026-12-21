import 'package:hokm/features/game/domain/models/rank.dart';
import 'package:hokm/features/game/domain/models/suit.dart';

/// مدل تغییرناپذیر یک برگ بازی
class PlayingCard {
  const PlayingCard({required this.suit, required this.rank});

  final Suit suit;
  final Rank rank;

  String get id => '${suit.name}_${rank.name}';

  String get persianName => '${rank.fullPersianName} ${suit.persianName}';

  int get strength => rank.strength;

  Map<String, dynamic> toJson() => {
        'suit': suit.name,
        'rank': rank.name,
      };

  factory PlayingCard.fromJson(Map<String, dynamic> json) => PlayingCard(
        suit: Suit.fromJson(json['suit'] as String),
        rank: Rank.fromJson(json['rank'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayingCard &&
          runtimeType == other.runtimeType &&
          suit == other.suit &&
          rank == other.rank;

  @override
  int get hashCode => Object.hash(suit, rank);

  @override
  String toString() => '${rank.persianLabel}${suit.symbol}';
}
