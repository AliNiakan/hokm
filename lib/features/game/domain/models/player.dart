import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';

/// جایگاه بازیکن دور میز (به ترتیب پادساعت‌گرد: پایین -> راست -> بالا -> چپ)
enum PlayerSeat {
  south(0), // بازیکن انسان
  east(1), // حریف راست
  north(2), // یار روبه‌رو
  west(3); // حریف چپ

  const PlayerSeat(this.indexValue);

  final int indexValue;

  Team get team =>
      (this == PlayerSeat.south || this == PlayerSeat.north)
          ? Team.teamA
          : Team.teamB;

  PlayerSeat get next => PlayerSeat.values[(indexValue + 1) % 4];

  PlayerSeat get partner => PlayerSeat.values[(indexValue + 2) % 4];

  static PlayerSeat fromIndex(int index) => PlayerSeat.values[index % 4];

  static PlayerSeat fromJson(String value) => PlayerSeat.values.firstWhere(
        (s) => s.name == value,
        orElse: () => PlayerSeat.south,
      );
}

/// دو تیم بازی حکم
enum Team {
  teamA, // شما و یار
  teamB; // حریفان

  String get persianName =>
      this == Team.teamA ? AppStrings.yourTeam : AppStrings.enemyTeam;

  Team get other => this == Team.teamA ? Team.teamB : Team.teamA;

  static Team fromJson(String value) =>
      value == Team.teamA.name ? Team.teamA : Team.teamB;
}

/// سطح هوش مصنوعی
enum AiDifficulty {
  easy,
  normal,
  hard;

  String get persianName {
    switch (this) {
      case AiDifficulty.easy:
        return AppStrings.easy;
      case AiDifficulty.normal:
        return AppStrings.normal;
      case AiDifficulty.hard:
        return AppStrings.hard;
    }
  }

  String get description {
    switch (this) {
      case AiDifficulty.easy:
        return AppStrings.easyDesc;
      case AiDifficulty.normal:
        return AppStrings.normalDesc;
      case AiDifficulty.hard:
        return AppStrings.hardDesc;
    }
  }

  static AiDifficulty fromJson(String value) => AiDifficulty.values.firstWhere(
        (d) => d.name == value,
        orElse: () => AiDifficulty.normal,
      );
}

/// مدل بازیکن (انسان یا هوش مصنوعی)
class Player {
  const Player({
    required this.seat,
    required this.name,
    required this.isHuman,
    required this.avatarIndex,
    required this.hand,
  });

  final PlayerSeat seat;
  final String name;
  final bool isHuman;
  final int avatarIndex;
  final List<PlayingCard> hand;

  Team get team => seat.team;

  Player copyWith({
    List<PlayingCard>? hand,
    String? name,
  }) =>
      Player(
        seat: seat,
        name: name ?? this.name,
        isHuman: isHuman,
        avatarIndex: avatarIndex,
        hand: hand ?? this.hand,
      );

  Map<String, dynamic> toJson() => {
        'seat': seat.name,
        'name': name,
        'isHuman': isHuman,
        'avatarIndex': avatarIndex,
        'hand': hand.map((c) => c.toJson()).toList(),
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        seat: PlayerSeat.fromJson(json['seat'] as String),
        name: json['name'] as String,
        isHuman: json['isHuman'] as bool,
        avatarIndex: json['avatarIndex'] as int,
        hand: (json['hand'] as List<dynamic>)
            .map((e) => PlayingCard.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
