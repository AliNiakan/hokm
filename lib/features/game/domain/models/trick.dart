import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';

/// برگی که توسط یک بازیکن روی میز بازی شده است
class PlayedCard {
  const PlayedCard({required this.seat, required this.card});

  final PlayerSeat seat;
  final PlayingCard card;

  Map<String, dynamic> toJson() => {
        'seat': seat.name,
        'card': card.toJson(),
      };

  factory PlayedCard.fromJson(Map<String, dynamic> json) => PlayedCard(
        seat: PlayerSeat.fromJson(json['seat'] as String),
        card: PlayingCard.fromJson(json['card'] as Map<String, dynamic>),
      );
}

/// یک دور (تریک) شامل حداکثر ۴ برگ بازی‌شده روی میز
class Trick {
  const Trick({
    required this.leader,
    required this.plays,
    this.winner,
  });

  final PlayerSeat leader;
  final List<PlayedCard> plays;
  final PlayerSeat? winner;

  Suit? get leadSuit => plays.isEmpty ? null : plays.first.card.suit;

  bool get isComplete => plays.length == 4;

  Trick copyWith({
    List<PlayedCard>? plays,
    PlayerSeat? winner,
  }) =>
      Trick(
        leader: leader,
        plays: plays ?? this.plays,
        winner: winner ?? this.winner,
      );

  Map<String, dynamic> toJson() => {
        'leader': leader.name,
        'plays': plays.map((p) => p.toJson()).toList(),
        'winner': winner?.name,
      };

  factory Trick.fromJson(Map<String, dynamic> json) => Trick(
        leader: PlayerSeat.fromJson(json['leader'] as String),
        plays: (json['plays'] as List<dynamic>)
            .map((e) => PlayedCard.fromJson(e as Map<String, dynamic>))
            .toList(),
        winner: json['winner'] != null
            ? PlayerSeat.fromJson(json['winner'] as String)
            : null,
      );
}
