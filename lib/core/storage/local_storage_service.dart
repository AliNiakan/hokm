import 'dart:convert';

import 'package:hokm/core/storage/app_settings.dart';
import 'package:hokm/core/storage/match_stats.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// لایه انتزاع ذخیره‌سازی محلی (سازگار با Android و Flutter Web)
abstract interface class LocalStorageService {
  Future<void> saveGame(GameState state);
  Future<GameState?> loadGame();
  Future<void> clearSavedGame();

  Future<void> saveSettings(AppSettings settings);
  Future<AppSettings> loadSettings();

  Future<void> saveStats(MatchStats stats);
  Future<MatchStats> loadStats();

  Future<void> saveLastDifficulty(AiDifficulty difficulty);
  Future<AiDifficulty> loadLastDifficulty();
}

/// پیاده‌سازی آفلاین و چندسکویی با SharedPreferences
class SharedPrefsStorageService implements LocalStorageService {
  SharedPrefsStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keySavedGame = 'hokm_saved_game_v1';
  static const String _keySettings = 'hokm_settings_v1';
  static const String _keyStats = 'hokm_stats_v1';
  static const String _keyDifficulty = 'hokm_last_difficulty_v1';

  @override
  Future<void> saveGame(GameState state) async {
    try {
      final jsonStr = jsonEncode(state.toJson());
      await _prefs.setString(_keySavedGame, jsonStr);
    } catch (_) {
      // جلوگیری از کرش در صورت محدودیت حافظه مرورگر
    }
  }

  @override
  Future<GameState?> loadGame() async {
    try {
      final raw = _prefs.getString(_keySavedGame);
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return GameState.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearSavedGame() async {
    await _prefs.remove(_keySavedGame);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  @override
  Future<AppSettings> loadSettings() async {
    try {
      final raw = _prefs.getString(_keySettings);
      if (raw == null || raw.isEmpty) return const AppSettings();
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveStats(MatchStats stats) async {
    await _prefs.setString(_keyStats, jsonEncode(stats.toJson()));
  }

  @override
  Future<MatchStats> loadStats() async {
    try {
      final raw = _prefs.getString(_keyStats);
      if (raw == null || raw.isEmpty) return const MatchStats();
      return MatchStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const MatchStats();
    }
  }

  @override
  Future<void> saveLastDifficulty(AiDifficulty difficulty) async {
    await _prefs.setString(_keyDifficulty, difficulty.name);
  }

  @override
  Future<AiDifficulty> loadLastDifficulty() async {
    final raw = _prefs.getString(_keyDifficulty);
    if (raw == null) return AiDifficulty.normal;
    return AiDifficulty.fromJson(raw);
  }
}
