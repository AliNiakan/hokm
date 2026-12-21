import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';

/// رابط مشترک تمام سطوح هوش مصنوعی
abstract interface class HokmAi {
  /// انتخاب خال حکم بر اساس ۵ برگ اولیه خود بازیکن
  Suit chooseTrump(List<PlayingCard> initialFiveCards);

  /// انتخاب بهترین برگ مجاز با استفاده از اطلاعات علنی و دست خود
  PlayingCard chooseCard(AiObservation observation);
}
