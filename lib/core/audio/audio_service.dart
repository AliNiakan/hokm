import 'package:audioplayers/audioplayers.dart';

/// افکت‌های صوتی کاملاً آفلاین بازی حکم
enum GameSound {
  cardPlay('sounds/card_play.wav'),
  cardDeal('sounds/card_deal.wav'),
  buttonTap('sounds/button_tap.wav'),
  illegalMove('sounds/illegal_move.wav'),
  trumpSelect('sounds/trump_select.wav'),
  trickWin('sounds/trick_win.wav'),
  roundWin('sounds/round_win.wav'),
  roundLose('sounds/round_lose.wav'),
  matchWin('sounds/match_win.wav');

  const GameSound(this.assetPath);
  final String assetPath;
}

/// سرویس پخش افکت‌های صوتی محلی با مدیریت ایمن خطاها روی وب و اندروید
class AudioService {
  AudioService();

  bool enabled = true;

  Future<void> play(GameSound sound) async {
    if (!enabled) return;
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.release);
      await player.play(AssetSource(sound.assetPath), volume: 0.75);
      // آزادسازی ایمن بعد از اتمام پخش
      player.onPlayerComplete.first.then((_) => player.dispose()).ignore();
    } catch (_) {
      // جلوگیری از اختلال در گیم‌پلی در صورت عدم پشتیبانی صوت مرورگر
    }
  }
}
