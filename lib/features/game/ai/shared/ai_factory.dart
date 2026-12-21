import 'package:hokm/features/game/ai/easy/easy_ai.dart';
import 'package:hokm/features/game/ai/hard/hard_ai.dart';
import 'package:hokm/features/game/ai/normal/normal_ai.dart';
import 'package:hokm/features/game/ai/shared/hokm_ai.dart';
import 'package:hokm/features/game/domain/models/player.dart';

/// کارخانه ساخت هوش مصنوعی بر اساس سطح انتخابی
abstract final class AiFactory {
  static HokmAi create(AiDifficulty difficulty) {
    switch (difficulty) {
      case AiDifficulty.easy:
        return EasyAi();
      case AiDifficulty.normal:
        return NormalAi();
      case AiDifficulty.hard:
        return HardAi();
    }
  }
}
