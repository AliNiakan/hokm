import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/audio/audio_service.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/core/utilities/persian_numerals.dart';
import 'package:hokm/features/game/domain/models/game_state.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/suit.dart';
import 'package:hokm/features/game/domain/rules/hokm_rules.dart';
import 'package:hokm/features/game/presentation/providers/game_providers.dart';
import 'package:hokm/features/game/presentation/widgets/card_widget.dart';
import 'package:hokm/features/game/presentation/widgets/persian_avatar_widget.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';
import 'package:hokm/features/settings/presentation/settings_screen.dart';

/// صفحه اصلی میز بازی حکم (چهارنفره، واکنش‌گرا، تماماً فارسی و راست‌به‌چپ)
class GameTableScreen extends ConsumerStatefulWidget {
  const GameTableScreen({super.key});

  @override
  ConsumerState<GameTableScreen> createState() => _GameTableScreenState();
}

class _GameTableScreenState extends ConsumerState<GameTableScreen> {
  PlayingCard? _selectedCard;
  String? _toastMessage;
  Timer? _toastTimer;

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toastMessage = message);
    _toastTimer = Timer(const Duration(milliseconds: 2100), () {
      if (mounted) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  Future<void> _onCardTap(GameState state, PlayingCard card) async {
    if (state.phase != GamePhase.playing ||
        state.currentTurn != PlayerSeat.south) {
      ref.read(audioServiceProvider).play(GameSound.illegalMove);
      _showToast(AppStrings.notYourTurn);
      return;
    }

    final legal = HokmRules.isMoveLegal(
      card: card,
      hand: state.humanPlayer.hand,
      currentTrick: state.currentTrick,
    );

    if (!legal) {
      ref.read(audioServiceProvider).play(GameSound.illegalMove);
      _showToast(AppStrings.mustFollowSuit);
      setState(() => _selectedCard = null);
      return;
    }

    if (_selectedCard == card) {
      setState(() => _selectedCard = null);
      final err = await ref
          .read(gameControllerProvider.notifier)
          .playCardByHuman(card);
      if (err != null && mounted) {
        _showToast(err);
      }
    } else {
      ref.read(audioServiceProvider).play(GameSound.buttonTap);
      setState(() => _selectedCard = card);
    }
  }

  void _showPauseDialog(BuildContext context, GameState state) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.pause),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(AppStrings.resume),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.settings_rounded),
                label: const Text(AppStrings.settings),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(AppStrings.restartGame),
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  setState(() => _selectedCard = null);
                  await ref
                      .read(gameControllerProvider.notifier)
                      .startNewMatch(state.difficulty);
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                icon: const Icon(
                  Icons.exit_to_app_rounded,
                  color: AppColors.mutedText,
                ),
                label: const Text(
                  AppStrings.exitToMenu,
                  style: TextStyle(color: AppColors.mutedText),
                ),
                onPressed: () {
                  ref.invalidate(hasSavedGameProvider);
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider);
    final settings = ref.watch(settingsProvider);

    if (state == null) {
      return const Scaffold(
        body: PersianPatternBackground(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.gold),
          ),
        ),
      );
    }

    // اگر کارت انتخاب‌شده دیگر در دست بازیکن نیست، انتخاب را پاک کن
    if (_selectedCard != null &&
        !state.humanPlayer.hand.contains(_selectedCard)) {
      _selectedCard = null;
    }

    return Scaffold(
      body: PersianPatternBackground(
        showTableFrame: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 520;
              final handCardWidth =
                  (constraints.maxWidth / 9.2).clamp(48.0, 82.0);
              final handCardHeight = handCardWidth * 1.44;
              final trickCardWidth =
                  (math.min(constraints.maxWidth, constraints.maxHeight) * 0.125)
                      .clamp(50.0, 78.0);
              final trickCardHeight = trickCardWidth * 1.44;

              return Stack(
                children: [
                  Column(
                    children: [
                      // نوار بالای میز: امتیاز، حکم، پیشنهاد، توقف
                      _TopHudBar(
                        state: state,
                        compact: isCompact,
                        onPause: () => _showPauseDialog(context, state),
                        onHint: () {
                          ref
                              .read(gameControllerProvider.notifier)
                              .requestHint();
                        },
                      ),
                      // ناحیه یار (بالا)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: PersianAvatarWidget(
                          player: state.playerAt(PlayerSeat.north),
                          isActiveTurn: state.phase == GamePhase.playing &&
                              state.currentTurn == PlayerSeat.north,
                          isHakem: state.hakem == PlayerSeat.north,
                          compact: isCompact,
                        ),
                      ),
                      // مرکز میز شامل دو حریف چپ و راست + ۴ برگ روی میز
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            children: [
                              // در چیدمان RTL، اولین فرزند سمت راست است (East = حریف راست)
                              PersianAvatarWidget(
                                player: state.playerAt(PlayerSeat.east),
                                isActiveTurn:
                                    state.phase == GamePhase.playing &&
                                        state.currentTurn == PlayerSeat.east,
                                isHakem: state.hakem == PlayerSeat.east,
                                compact: true,
                              ),
                              // مرکز میز (نمایش برگ‌های دور فعلی)
                              Expanded(
                                child: _CenterTrickArea(
                                  state: state,
                                  cardWidth: trickCardWidth,
                                  cardHeight: trickCardHeight,
                                  backStyle: settings.cardBackStyle,
                                ),
                              ),
                              // در چیدمان RTL، آخرین فرزند سمت چپ است (West = حریف چپ)
                              PersianAvatarWidget(
                                player: state.playerAt(PlayerSeat.west),
                                isActiveTurn:
                                    state.phase == GamePhase.playing &&
                                        state.currentTurn == PlayerSeat.west,
                                isHakem: state.hakem == PlayerSeat.west,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // نوار وضعیت نوبت بازیکن و پیام راهنما
                      _TurnStatusStrip(
                        state: state,
                        selectedCard: _selectedCard,
                        toastMessage: _toastMessage,
                      ),
                      // دست بازیکن انسان (پایین)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: 10,
                          top: 4,
                          left: 8,
                          right: 8,
                        ),
                        child: _PlayerHandBar(
                          state: state,
                          selectedCard: _selectedCard,
                          cardWidth: handCardWidth,
                          cardHeight: handCardHeight,
                          backStyle: settings.cardBackStyle,
                          reduceAnimations: settings.reduceAnimations,
                          onCardTap: (card) => _onCardTap(state, card),
                        ),
                      ),
                    ],
                  ),
                  // پنجره انتخاب حکم توسط حاکم انسان
                  if (state.phase == GamePhase.selectingTrump &&
                      state.hakem == PlayerSeat.south)
                    _TrumpSelectorOverlay(
                      onSelect: (suit) => ref
                          .read(gameControllerProvider.notifier)
                          .selectTrumpByHuman(suit),
                    ),
                  // پنجره پایان دست
                  if (state.phase == GamePhase.roundComplete &&
                      state.lastRoundResult != null)
                    _RoundResultOverlay(
                      result: state.lastRoundResult!,
                      teamAScore: state.teamAScore,
                      teamBScore: state.teamBScore,
                      onContinue: () => ref
                          .read(gameControllerProvider.notifier)
                          .startNextRound(),
                    ),
                  // پنجره پایان کل بازی
                  if (state.phase == GamePhase.matchComplete)
                    _MatchResultOverlay(
                      state: state,
                      onReplay: () => ref
                          .read(gameControllerProvider.notifier)
                          .startNewMatch(state.difficulty),
                      onMenu: () {
                        ref.invalidate(hasSavedGameProvider);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopHudBar extends StatelessWidget {
  const _TopHudBar({
    required this.state,
    required this.compact,
    required this.onPause,
    required this.onHint,
  });

  final GameState state;
  final bool compact;
  final VoidCallback onPause;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final canHint = state.phase == GamePhase.playing &&
        state.currentTurn == PlayerSeat.south;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.panelSurface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.4),
          width: 1.1,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: AppStrings.pause,
            icon: const Icon(Icons.menu_rounded, color: AppColors.ivory),
            onPressed: onPause,
          ),
          const SizedBox(width: 4),
          // امتیاز کل
          _ScoreBadge(
            label: AppStrings.yourTeam,
            score: state.teamAScore,
            tricks: state.teamATricks,
            color: AppColors.turquoiseLight,
            compact: compact,
          ),
          const SizedBox(width: 8),
          _ScoreBadge(
            label: AppStrings.enemyTeam,
            score: state.teamBScore,
            tricks: state.teamBTricks,
            color: AppColors.burgundyLight,
            compact: compact,
          ),
          const Spacer(),
          // نشانگر خال حکم
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.deepTealDark,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.hokm,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 5),
                if (state.trumpSuit != null) ...[
                  Image.asset(
                    suitAssetPath(state.trumpSuit!),
                    width: compact ? 18 : 20,
                    height: compact ? 18 : 20,
                    fit: BoxFit.contain,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 4),
                    Text(
                      state.trumpSuit!.persianName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.ivory,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ] else
                  const Text(
                    '؟',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // دکمه پیشنهاد هوشمند
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: AppStrings.hintLabel,
            icon: Icon(
              Icons.lightbulb_rounded,
              color: canHint ? AppColors.goldLight : AppColors.mutedText,
            ),
            onPressed: canHint ? onHint : null,
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({
    required this.label,
    required this.score,
    required this.tricks,
    required this.color,
    required this.compact,
  });

  final String label;
  final int score;
  final int tricks;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compact) ...[
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.ivoryDark),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            PersianNumerals.fromInt(score),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '(${PersianNumerals.fromInt(tricks)})',
            style: const TextStyle(fontSize: 11, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _CenterTrickArea extends StatelessWidget {
  const _CenterTrickArea({
    required this.state,
    required this.cardWidth,
    required this.cardHeight,
    required this.backStyle,
  });

  final GameState state;
  final double cardWidth;
  final double cardHeight;
  final CardBackStyle backStyle;

  PlayingCard? _cardForSeat(PlayerSeat seat) {
    for (final p in state.currentTrick.plays) {
      if (p.seat == seat) return p.card;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final winner = state.currentTrick.winner;

    Widget buildSlot(PlayerSeat seat) {
      final card = _cardForSeat(seat);
      if (card == null) {
        return SizedBox(width: cardWidth, height: cardHeight);
      }
      return TweenAnimationBuilder<double>(
        key: ValueKey('${state.completedTricks.length}_${card.id}'),
        tween: Tween(begin: 0.65, end: 1.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform.scale(
          scale: scale,
          child: child,
        ),
        child: CardWidget(
          card: card,
          width: cardWidth,
          height: cardHeight,
          backStyle: backStyle,
          isTrump: card.suit == state.trumpSuit,
          isWinningHighlight: winner == seat,
        ),
      );
    }

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // بالا: یار
              buildSlot(PlayerSeat.north),
              const SizedBox(height: 6),
              // میانه: چپ (west) و راست (east)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildSlot(PlayerSeat.west),
                  SizedBox(width: cardWidth * 0.45),
                  buildSlot(PlayerSeat.east),
                ],
              ),
              const SizedBox(height: 6),
              // پایین: بازیکن انسان
              buildSlot(PlayerSeat.south),
            ],
          ),
        ),
      ),
    );
  }
}

class _TurnStatusStrip extends StatelessWidget {
  const _TurnStatusStrip({
    required this.state,
    required this.selectedCard,
    required this.toastMessage,
  });

  final GameState state;
  final PlayingCard? selectedCard;
  final String? toastMessage;

  @override
  Widget build(BuildContext context) {
    String text;
    Color accent = AppColors.goldLight;
    if (toastMessage != null) {
      text = toastMessage!;
      accent = AppColors.warningAmber;
    } else if (state.phase == GamePhase.trickComplete &&
        state.currentTrick.winner != null) {
      final winner = state.playerAt(state.currentTrick.winner!);
      text = 'برنده این دور: ${winner.name}';
      accent = winner.team == Team.teamA
          ? AppColors.emeraldWin
          : AppColors.burgundyLight;
    } else if (state.phase == GamePhase.selectingTrump) {
      text = state.hakem == PlayerSeat.south
          ? AppStrings.selectTrumpPrompt
          : AppStrings.waitingForTrump;
    } else if (state.isHumanTurn) {
      text = selectedCard != null
          ? '${selectedCard!.persianName} • ${AppStrings.tapAgainOrPlay}'
          : '${AppStrings.yourTurn} • ${AppStrings.playACard}';
      accent = AppColors.goldLight;
    } else {
      final active = state.playerAt(state.currentTurn);
      text = 'نوبت ${active.name}...';
      accent = AppColors.mutedText;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Container(
          key: ValueKey(text),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.panelSurface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.5)),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: accent,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerHandBar extends StatelessWidget {
  const _PlayerHandBar({
    required this.state,
    required this.selectedCard,
    required this.cardWidth,
    required this.cardHeight,
    required this.backStyle,
    required this.reduceAnimations,
    required this.onCardTap,
  });

  final GameState state;
  final PlayingCard? selectedCard;
  final double cardWidth;
  final double cardHeight;
  final CardBackStyle backStyle;
  final bool reduceAnimations;
  final ValueChanged<PlayingCard> onCardTap;

  @override
  Widget build(BuildContext context) {
    final hand = state.humanPlayer.hand;
    if (hand.isEmpty) {
      return SizedBox(height: cardHeight + 18);
    }

    final legalMoves = state.phase == GamePhase.playing && state.isHumanTurn
        ? HokmRules.getLegalMoves(
            hand: hand,
            currentTrick: state.currentTrick,
          ).toSet()
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxAvailable = constraints.maxWidth - 8;
        final count = hand.length;
        final naturalStep = cardWidth * 0.78;
        final step = count <= 1
            ? 0.0
            : math.min(
                naturalStep,
                (maxAvailable - cardWidth) / (count - 1),
              );
        final totalWidth = cardWidth + (count - 1) * step;

        return SizedBox(
          height: cardHeight + 22,
          child: Center(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: totalWidth,
                height: cardHeight + 22,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < count; i++)
                      Positioned(
                        left: i * step,
                        bottom: 0,
                        child: AnimatedSlide(
                          duration: Duration(
                            milliseconds: reduceAnimations ? 40 : 150,
                          ),
                          offset: Offset(
                            0,
                            selectedCard == hand[i] ? -0.18 : 0.0,
                          ),
                          child: CardWidget(
                            card: hand[i],
                            width: cardWidth,
                            height: cardHeight,
                            backStyle: backStyle,
                            isSelected: selectedCard == hand[i],
                            isHint: state.hintCard == hand[i],
                            isTrump: hand[i].suit == state.trumpSuit,
                            isPlayable: legalMoves == null ||
                                legalMoves.contains(hand[i]),
                            onTap: () => onCardTap(hand[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TrumpSelectorOverlay extends StatelessWidget {
  const _TrumpSelectorOverlay({required this.onSelect});

  final ValueChanged<Suit> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(22),
          constraints: const BoxConstraints(maxWidth: 380),
          decoration: BoxDecoration(
            color: AppColors.deepTeal,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/suits/trump.png',
                width: 46,
                height: 46,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.selectTrumpPrompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory,
                ),
              ),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  for (final suit in Suit.values)
                    Material(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => onSelect(suit),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.goldDark,
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                suitAssetPath(suit),
                                width: 38,
                                height: 38,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                suit.persianName,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: suit.isRed
                                      ? AppColors.cardRed
                                      : AppColors.cardBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundResultOverlay extends StatelessWidget {
  const _RoundResultOverlay({
    required this.result,
    required this.teamAScore,
    required this.teamBScore,
    required this.onContinue,
  });

  final RoundResult result;
  final int teamAScore;
  final int teamBScore;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final won = result.winningTeam == Team.teamA;
    final bonusText = result.isHakemKot
        ? AppStrings.hakemKotBonus
        : (result.isKot ? AppStrings.kotBonus : null);

    return Container(
      color: Colors.black.withValues(alpha: 0.62),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: AppColors.deepTeal,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: won ? AppColors.goldLight : AppColors.burgundyLight,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                won ? Icons.emoji_events_rounded : Icons.shield_rounded,
                color: won ? AppColors.goldLight : AppColors.burgundyLight,
                size: 46,
              ),
              const SizedBox(height: 10),
              Text(
                '${AppStrings.roundFinished} ${PersianNumerals.fromInt(result.roundNumber)}',
                style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                won ? AppStrings.yourTeamWonRound : AppStrings.enemyTeamWonRound,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory,
                ),
              ),
              if (bonusText != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold),
                  ),
                  child: Text(
                    bonusText,
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'دورهای این دست: ${PersianNumerals.fromInt(result.teamATricks)} - ${PersianNumerals.fromInt(result.teamBTricks)}',
                style: const TextStyle(color: AppColors.ivoryDark),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.matchScore}: ${PersianNumerals.fromInt(teamAScore)} - ${PersianNumerals.fromInt(teamBScore)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onContinue,
                  child: const Text(AppStrings.nextRound),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchResultOverlay extends StatelessWidget {
  const _MatchResultOverlay({
    required this.state,
    required this.onReplay,
    required this.onMenu,
  });

  final GameState state;
  final VoidCallback onReplay;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final won = state.winningTeam == Team.teamA;

    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(26),
          constraints: const BoxConstraints(maxWidth: 380),
          decoration: BoxDecoration(
            color: AppColors.deepTeal,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: won ? AppColors.goldLight : AppColors.burgundyLight,
              width: 2.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                won ? Icons.workspace_premium_rounded : Icons.sentiment_dissatisfied_rounded,
                color: won ? AppColors.goldLight : AppColors.burgundyLight,
                size: 56,
              ),
              const SizedBox(height: 10),
              const Text(
                AppStrings.matchFinished,
                style: TextStyle(color: AppColors.mutedText, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                won ? AppStrings.yourTeamWonMatch : AppStrings.enemyTeamWonMatch,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${PersianNumerals.fromInt(state.teamAScore)} - ${PersianNumerals.fromInt(state.teamBScore)}',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldLight,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text(AppStrings.playAgain),
                  onPressed: onReplay,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onMenu,
                  child: const Text(AppStrings.backToMenu),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
