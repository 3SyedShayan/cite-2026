import 'package:flutter/material.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';

/// Static in-app catalogue of all achievement badges (0 Firestore reads).
abstract class BadgeCatalog {
  static const List<BadgeDefinition> all = [
    // ── Focus Milestones ────────────────────────────────────────────────────
    BadgeDefinition(
      id: 'first_session',
      name: 'First Spark',
      description: 'Complete your first focus session.',
      category: BadgeCategory.focus,
      tier: BadgeTier.bronze,
      targetValue: 1,
      icon: Icons.bolt_rounded,
    ),
    BadgeDefinition(
      id: 'sessions_10',
      name: 'Getting Into Rhythm',
      description: 'Complete 10 focus sessions.',
      category: BadgeCategory.focus,
      tier: BadgeTier.silver,
      targetValue: 10,
      icon: Icons.repeat_rounded,
    ),
    BadgeDefinition(
      id: 'sessions_100',
      name: 'Century Scholar',
      description: 'Complete 100 focus sessions.',
      category: BadgeCategory.focus,
      tier: BadgeTier.gold,
      targetValue: 100,
      icon: Icons.workspace_premium_rounded,
    ),
    BadgeDefinition(
      id: 'deep_work_60',
      name: 'Deep Diver',
      description: 'Complete a 60-minute focus session.',
      category: BadgeCategory.focus,
      tier: BadgeTier.silver,
      targetValue: 60,
      icon: Icons.psychology_rounded,
    ),
    BadgeDefinition(
      id: 'minutes_600',
      name: '10-Hour Club',
      description: 'Accumulate 600 focused minutes.',
      category: BadgeCategory.focus,
      tier: BadgeTier.silver,
      targetValue: 600,
      icon: Icons.hourglass_bottom_rounded,
    ),
    BadgeDefinition(
      id: 'minutes_3000',
      name: '50-Hour Veteran',
      description: 'Accumulate 3,000 focused minutes.',
      category: BadgeCategory.focus,
      tier: BadgeTier.gold,
      targetValue: 3000,
      icon: Icons.military_tech_rounded,
    ),

    // ── Consistency & Streaks ───────────────────────────────────────────────
    BadgeDefinition(
      id: 'streak_3',
      name: '3-Day Spark',
      description: 'Reach a 3-day consecutive study streak.',
      category: BadgeCategory.consistency,
      tier: BadgeTier.bronze,
      targetValue: 3,
      icon: Icons.local_fire_department_rounded,
    ),
    BadgeDefinition(
      id: 'streak_7',
      name: 'Week Warrior',
      description: 'Reach a 7-day consecutive study streak.',
      category: BadgeCategory.consistency,
      tier: BadgeTier.silver,
      targetValue: 7,
      icon: Icons.whatshot_rounded,
    ),
    BadgeDefinition(
      id: 'streak_14',
      name: 'Fortnight Flow',
      description: 'Reach a 14-day consecutive study streak.',
      category: BadgeCategory.consistency,
      tier: BadgeTier.gold,
      targetValue: 14,
      icon: Icons.auto_awesome_rounded,
    ),
    BadgeDefinition(
      id: 'streak_30',
      name: 'Unstoppable Month',
      description: 'Reach a 30-day consecutive study streak.',
      category: BadgeCategory.consistency,
      tier: BadgeTier.platinum,
      targetValue: 30,
      icon: Icons.diamond_rounded,
    ),

    // ── Habits & Daily Goals ────────────────────────────────────────────────
    BadgeDefinition(
      id: 'goal_hit_1',
      name: 'Goal Crusher',
      description: 'Hit 100% of your daily study goal.',
      category: BadgeCategory.habits,
      tier: BadgeTier.bronze,
      targetValue: 1,
      icon: Icons.flag_rounded,
    ),
    BadgeDefinition(
      id: 'goal_streak_7',
      name: 'Perfect Week',
      description: 'Hit your daily study goal 7 days in a row.',
      category: BadgeCategory.habits,
      tier: BadgeTier.gold,
      targetValue: 7,
      icon: Icons.verified_rounded,
    ),
    BadgeDefinition(
      id: 'early_bird',
      name: 'Early Bird',
      description: 'Finish a focus session before 8:00 AM.',
      category: BadgeCategory.habits,
      tier: BadgeTier.bronze,
      targetValue: 1,
      icon: Icons.wb_sunny_rounded,
    ),
    BadgeDefinition(
      id: 'night_owl',
      name: 'Night Owl',
      description: 'Finish a focus session after 10:00 PM.',
      category: BadgeCategory.habits,
      tier: BadgeTier.bronze,
      targetValue: 1,
      icon: Icons.nights_stay_rounded,
    ),

    // ── Explorer (Future Study Places) ──────────────────────────────────────
    BadgeDefinition(
      id: 'fav_places_3',
      name: 'Spot Scout',
      description: 'Save 3 favourite nearby study spots.',
      category: BadgeCategory.explorer,
      tier: BadgeTier.bronze,
      targetValue: 3,
      icon: Icons.bookmark_added_rounded,
    ),
    BadgeDefinition(
      id: 'reviews_3',
      name: 'Community Guide',
      description: 'Publish 3 study spot reviews.',
      category: BadgeCategory.explorer,
      tier: BadgeTier.silver,
      targetValue: 3,
      icon: Icons.rate_review_rounded,
    ),
  ];

  static final Map<String, BadgeDefinition> _byId = {
    for (final badge in all) badge.id: badge,
  };

  /// Looks up a badge by [id], returning `null` if unknown.
  static BadgeDefinition? byId(String? id) => id == null ? null : _byId[id];
}
