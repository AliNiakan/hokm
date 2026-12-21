import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/audio/audio_service.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/core/storage/app_settings.dart';
import 'package:hokm/core/storage/local_storage_service.dart';
import 'package:hokm/core/storage/match_stats.dart';
import 'package:hokm/features/game/ai/hard/hard_ai.dart';
import 'package:hokm/features/game/ai/shared/ai_factory.dart';
import 'package:hokm/features/game/ai/shared/ai_observation.dart';
import 'package:hokm/features/game/domain/engine/hokm_engine.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';

/// ارائه‌دهنده سرویس ذخیره‌سازی (در main با SharedPreferences مقداردهی می‌شود)
final storageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('storageServiceProvider باید در main override شود.');
});

/// ارائه‌دهنده سرویس صوت
final audioServiceProvider = Provider<AudioService>((ref) => AudioService());

/// کنترلر تنظیمات کاربر
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final audio = ref.watch(audioServiceProvider);
  return SettingsNotifier(storage, audio);
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._storage, this._audio) : super(const AppSettings()) {
    _load();
  }

  final LocalStorageService _storage;
  final AudioService _audio;

  Future<void> _load() async {
    final loaded = await _storage.loadSettings();
    _audio.enabled = loaded.soundEnabled;
    if (mounted) state = loaded;
  }

  Future<void> update(AppSettings next) async {
    _audio.enabled = next.soundEnabled;
    state = next;
    await _storage.saveSettings(next);
  }
}

/// کنترلر آمار و سوابق بازیکن
final statsProvider = StateNotifierProvider<StatsNotifier, MatchStats>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return StatsNotifier(storage);
});

class StatsNotifier extends StateNotifier<MatchStats> {
  StatsNotifier(this._storage) : super(const MatchStats()) {
    _load();
  }

  final LocalStorageService _storage;

  Future<void> _load() async {
    final loaded = await _storage.loadStats();
    if (mounted) state = loaded;
  }

  Future<void> recordRound({
    required bool wonRound,
    required bool scoredKot,
  }) async {
    state = state.recordRound(wonRound: wonRound, scoredKot: scoredKot);
    await _storage.saveStats(state);
  }

  Future<void> recordMatchEnd({
    required bool won,
    required AiDifficulty difficulty,
    required int teamAScore,
    required int teamBScore,
  }) async {
    state = state.recordMatchEnd(
      won: won,
      difficulty: difficulty,
      teamAScore: teamAScore,
      teamBScore: teamBScore,
    );
    await _storage.saveStats(state);
  }

  Future<void> reset() async {
    state = const MatchStats();
    await _storage.saveStats(state);
  }
}

/// بررسی وجود بازی ذخیره‌شده برای دکمه «ادامه بازی»
final hasSavedGameProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  final saved = await storage.loadGame();
  return saved != null && saved.phase != GamePhase.matchComplete;
});

/// کنترلر اصلی جریان بازی حکم
final gameControllerProvider =
    StateNotifierProvider<GameController, GameState?>((ref) {
  return GameController(
    engine: HokmEngine(),
    storage: ref.watch(storageServiceProvider),
    audio: ref.watch(audioServiceProvider),
    ref: ref,
  );
});

class GameController extends StateNotifier<GameState?> {
  GameController({
    required HokmEngine engine,
    required LocalStorageService storage,
    required AudioService audio,
    required Ref ref,
  })  : _engine = engine,
        _storage = storage,
        _audio = audio,
        _ref = ref,
        super(null);

  final HokmEngine _engine;
  final LocalStorageService _storage;
  final AudioService _audio;
  final Ref _ref;

  Timer? _aiTimer;
  int _sessionToken = 0;

  void _cancelTimers() {
    _aiTimer?.cancel();
    _aiTimer = null;
    _sessionToken++;
  }

  Duration _delay(int baseMs) {
    final settings = _ref.read(settingsProvider);
    if (settings.reduceAnimations) {
      return Duration(milliseconds: (baseMs * 0.45).round());
    }
    return Duration(milliseconds: (baseMs * settings.animationSpeed.multiplier).round());
  }

  Future<void> startNewMatch(AiDifficulty difficulty) async {
    _cancelTimers();
    await _storage.saveLastDifficulty(difficulty);
    final newState = _engine.startNewMatch(difficulty: difficulty);
    state = newState;
    await _storage.saveGame(newState);
    _audio.play(GameSound.cardDeal);
    _scheduleAiIfNeeded();
  }

  Future<bool> resumeSavedGame() async {
    _cancelTimers();
    final saved = await _storage.loadGame();
    if (saved == null || saved.phase == GamePhase.matchComplete) {
      return false;
    }
    state = saved;
    _scheduleAiIfNeeded();
    return true;
  }

  Future<void> startNextRound() async {
    final current = state;
    if (current == null) return;
    _cancelTimers();
    final next = _engine.startNextRound(current);
    state = next;
    await _storage.saveGame(next);
    _audio.play(GameSound.cardDeal);
    _scheduleAiIfNeeded();
  }

  Future<void> selectTrumpByHuman(Suit suit) async {
    final current = state;
    if (current == null ||
        current.phase != GamePhase.selectingTrump ||
        current.hakem != PlayerSeat.south) {
      return;
    }
    _cancelTimers();
    final updated = _engine.selectTrump(state: current, trumpSuit: suit);
    state = updated;
    await _storage.saveGame(updated);
    _audio.play(GameSound.trumpSelect);
    _scheduleAiIfNeeded();
  }

  /// تلاش بازیکن انسان برای بازی کردن یک برگ
  /// اگر حرکت غیرقانونی باشد، پیام فارسی برمی‌گرداند.
  Future<String?> playCardByHuman(PlayingCard card) async {
    final current = state;
    if (current == null) return null;
    if (current.phase != GamePhase.playing ||
        current.currentTurn != PlayerSeat.south) {
      _audio.play(GameSound.illegalMove);
      return AppStrings.notYourTurn;
    }

    final isLegal = HokmRules.isMoveLegal(
      card: card,
      hand: current.humanPlayer.hand,
      currentTrick: current.currentTrick,
    );
    if (!isLegal) {
      _audio.play(GameSound.illegalMove);
      return AppStrings.mustFollowSuit;
    }

    _cancelTimers();
    final updated = _engine.playCard(
      state: current,
      seat: PlayerSeat.south,
      card: card,
    );
    state = updated;
    _audio.play(GameSound.cardPlay);
    await _storage.saveGame(updated);
    _scheduleAiIfNeeded();
    return null;
  }

  /// پیشنهاد هوشمند بدون تقلب (تنها از اطلاعات قانونی بازیکن استفاده می‌کند)
  void requestHint() {
    final current = state;
    if (current == null ||
        current.phase != GamePhase.playing ||
        current.currentTurn != PlayerSeat.south) {
      return;
    }
    final observation = AiObservation.fromGameState(
      state: current,
      seat: PlayerSeat.south,
    );
    final suggestion = HardAi().chooseCard(observation);
    state = current.copyWith(hintCard: suggestion);
    _audio.play(GameSound.buttonTap);
  }

  void _scheduleAiIfNeeded() {
    final current = state;
    if (current == null) return;
    final token = _sessionToken;

    if (current.phase == GamePhase.selectingTrump &&
        current.hakem != PlayerSeat.south) {
      _aiTimer = Timer(_delay(850), () {
        if (!mounted || token != _sessionToken) return;
        _performAiTrumpSelection();
      });
      return;
    }

    if (current.phase == GamePhase.playing &&
        current.currentTurn != PlayerSeat.south) {
      _aiTimer = Timer(_delay(620), () {
        if (!mounted || token != _sessionToken) return;
        _performAiPlay();
      });
      return;
    }

    if (current.phase == GamePhase.trickComplete) {
      _aiTimer = Timer(_delay(1050), () {
        if (!mounted || token != _sessionToken) return;
        _performFinalizeTrick();
      });
    }
  }

  Future<void> _performAiTrumpSelection() async {
    final current = state;
    if (current == null ||
        current.phase != GamePhase.selectingTrump ||
        current.hakem == PlayerSeat.south) {
      return;
    }
    final ai = AiFactory.create(current.difficulty);
    final chosen = ai.chooseTrump(current.playerAt(current.hakem).hand);
    final updated = _engine.selectTrump(state: current, trumpSuit: chosen);
    state = updated;
    await _storage.saveGame(updated);
    _audio.play(GameSound.trumpSelect);
    _scheduleAiIfNeeded();
  }

  Future<void> _performAiPlay() async {
    final current = state;
    if (current == null ||
        current.phase != GamePhase.playing ||
        current.currentTurn == PlayerSeat.south) {
      return;
    }
    final ai = AiFactory.create(current.difficulty);
    final observation = AiObservation.fromGameState(
      state: current,
      seat: current.currentTurn,
    );
    final card = ai.chooseCard(observation);
    final updated = _engine.playCard(
      state: current,
      seat: current.currentTurn,
      card: card,
    );
    state = updated;
    _audio.play(GameSound.cardPlay);
    await _storage.saveGame(updated);
    _scheduleAiIfNeeded();
  }

  Future<void> _performFinalizeTrick() async {
    final current = state;
    if (current == null || current.phase != GamePhase.trickComplete) return;
    final trickWinner = current.currentTrick.winner;
    final updated = _engine.finalizeTrick(current);
    state = updated;

    if (updated.phase == GamePhase.roundComplete ||
        updated.phase == GamePhase.matchComplete) {
      final result = updated.lastRoundResult;
      if (result != null) {
        final humanWonRound = result.winningTeam == Team.teamA;
        await _ref.read(statsProvider.notifier).recordRound(
              wonRound: humanWonRound,
              scoredKot: humanWonRound && result.isKot,
            );
      }

      if (updated.phase == GamePhase.matchComplete) {
        final humanWonMatch = updated.winningTeam == Team.teamA;
        await _ref.read(statsProvider.notifier).recordMatchEnd(
              won: humanWonMatch,
              difficulty: updated.difficulty,
              teamAScore: updated.teamAScore,
              teamBScore: updated.teamBScore,
            );
        await _storage.clearSavedGame();
        _ref.invalidate(hasSavedGameProvider);
        _audio.play(humanWonMatch ? GameSound.matchWin : GameSound.roundLose);
      } else {
        await _storage.saveGame(updated);
        _audio.play(
          updated.lastRoundResult?.winningTeam == Team.teamA
              ? GameSound.roundWin
              : GameSound.roundLose,
        );
      }
      return;
    }

    if (trickWinner?.team == Team.teamA) {
      _audio.play(GameSound.trickWin);
    }
    await _storage.saveGame(updated);
    _scheduleAiIfNeeded();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
