import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart' show Curves;

import '../../../models/seduced_play.dart';
import '../../game_constants.dart';
import '../../systems/hud_layout.dart';
import '../../systems/intent_texts.dart';
import '../card_component.dart';
import '../entities/hero_card.dart';
import 'board_shout.dart';
import 'slash_effect.dart';

/// Les gestes d'une carte ou d'une signature séduite (biomes, vague 5, V16,
/// V17, V29), à la place de l'élan du héros et du vol de la carte. Qui réduit
/// les animations n'en garde que le cri et l'état (V31).
abstract final class SeductionGesture {
  // --- Le héros ---

  static const int _sparks = 22;

  /// Le haut du cri, en part de l'écran : aux pieds du boss, sans couvrir la
  /// barre du héros, qui perd peut-être des PV.
  static const double _shoutTop = 0.435;

  /// Le « non » du héros qui refuse : sa portée, en px réf de plateau, et la
  /// durée d'un aller.
  static const double _shakeReach = 12;
  static const double _shakeSeconds = 0.06;

  /// Le héros refuse, ou se frappe : une fois par carte ou signature séduite,
  /// l'état déjà écrit, juste avant [ofCard] pour une carte.
  static void ofHero(HeroCard hero, SeducedPlay seduced) {
    final game = hero.game;
    final l10n = hero.l10n;
    game.add(
      BoardShout(
        seduced.isRefused
            ? l10n.seductionRefusedShout
            : l10n.seductionTurnedShout,
        top: _shoutTop,
      ),
    );
    if (game.reducesAnimations) return;
    hero.spawnDamageParticles(color: IntentPips.charmColor, count: _sparks);
    if (!seduced.isRefused) return;
    hero.swayed.add(
      MoveEffect.by(
        Vector2(_shakeReach * game.boardUnit.s, 0),
        EffectController(
          duration: _shakeSeconds,
          alternate: true,
          repeatCount: 3,
        ),
      ),
    );
  }

  // --- La carte ---

  static const double _riseSeconds = 0.16;
  static const double _shiverSeconds = 0.05;
  static const double _fallSeconds = 0.38;

  static const double _windUpSeconds = 0.3;
  static const double _holdSeconds = 0.12;
  static const double _slamSeconds = 0.11;
  static const double _vanishSeconds = 0.12;

  /// D'où elle fond sur le héros, depuis son corps, en px réf de HUD.
  static final Vector2 _windUpFrom = Vector2(9 * hudCqw, -4.5 * hudCqw);

  /// [card] quitte la main sans voler vers sa cible : refusée, elle grise,
  /// tremble et tombe à la défausse ; retournée, elle fond sur le héros.
  /// [onImpact] montre ce que l'état retient ; [onComplete] ôte la carte et rend
  /// la main au joueur : l'écran attend tant qu'il n'est pas venu.
  static void ofCard(
    CardComponent card,
    SeducedPlay seduced, {
    required VoidCallback onImpact,
    required VoidCallback onComplete,
  }) {
    final hero = card.game.heroCard;
    if (card.game.reducesAnimations || (!seduced.isRefused && hero == null)) {
      onImpact();
      onComplete();
    } else if (seduced.isRefused) {
      _refuse(card, onImpact, onComplete);
    } else {
      _turn(card, hero!, onImpact, onComplete);
    }
  }

  static void _refuse(
    CardComponent card,
    VoidCallback onImpact,
    VoidCallback onComplete,
  ) {
    final unit = card.game.hudUnit;
    final screen = card.game.size;
    final pile = HudLayout.of(Size(screen.x, screen.y));
    final shiver = 0.45 * hudCqw * unit;
    Effect shake(double reach) => MoveEffect.by(
          Vector2(reach * shiver, 0),
          EffectController(duration: _shiverSeconds),
        );
    card
      ..isCancelling = true
      ..refreshVisuals()
      ..add(
        SequenceEffect([
          CombinedEffect([
            MoveEffect.by(
              Vector2(0, -2 * hudCqw * unit),
              EffectController(duration: _riseSeconds, curve: Curves.easeOut),
            ),
            RotateEffect.to(0, EffectController(duration: _riseSeconds)),
          ]),
          for (final reach in const [1.0, -2.0, 2.0, -2.0, 2.0, -1.0])
            shake(reach),
          MoveEffect.by(
            Vector2.zero(),
            EffectController(duration: _holdSeconds),
            onComplete: onImpact,
          ),
          CombinedEffect([
            MoveEffect.to(
              Vector2(pile.discardPileCenter.dx, pile.discardPileCenter.dy),
              EffectController(
                duration: _fallSeconds,
                curve: Curves.easeInCubic,
              ),
            ),
            RotateEffect.by(
              0.45,
              EffectController(duration: _fallSeconds, curve: Curves.easeIn),
            ),
            ScaleEffect.to(
              Vector2.all(pile.pileSize.width / GameConstants.cardWidth),
              EffectController(duration: _fallSeconds, curve: Curves.easeIn),
            ),
          ]),
        ], onComplete: onComplete),
      );
  }

  static void _turn(
    CardComponent card,
    HeroCard hero,
    VoidCallback onImpact,
    VoidCallback onComplete,
  ) {
    final game = card.game;
    final target = hero.bodyCenter;
    EffectController windUp() =>
        EffectController(duration: _windUpSeconds, curve: Curves.easeOutCubic);
    card.add(
      SequenceEffect([
        CombinedEffect([
          MoveEffect.to(target + _windUpFrom * game.hudUnit, windUp()),
          RotateEffect.to(-pi * 0.8, windUp()),
          ScaleEffect.to(Vector2.all(game.handCardScale), windUp()),
        ]),
        MoveEffect.by(
          _windUpFrom * game.hudUnit * 0.15,
          EffectController(duration: _holdSeconds, curve: Curves.easeOut),
        ),
        MoveEffect.to(
          target,
          EffectController(duration: _slamSeconds, curve: Curves.easeInCubic),
          onComplete: () {
            final body = hero.silhouetteRect;
            game
              ..add(
                SlashEffect(
                  position: hero.bodyCenter,
                  size: Vector2(body.width, body.height) * 1.2,
                  color: IntentPips.charmColor,
                ),
              )
              ..shake.jolt(hudCqw * game.hudUnit);
            onImpact();
          },
        ),
        ScaleEffect.to(
          Vector2.zero(),
          EffectController(duration: _vanishSeconds),
        ),
      ], onComplete: onComplete),
    );
  }
}
