import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Grouping category for achievement badges.
enum BadgeCategory {
  focus('Focus'),
  consistency('Streaks'),
  habits('Habits'),
  explorer('Explorer');

  final String label;
  const BadgeCategory(this.label);
}

/// Rarity tier for badges, determining visual styling and one-time unlock XP.
enum BadgeTier {
  bronze(label: 'Bronze', bonusXp: 25, rankWeight: 1),
  silver(label: 'Silver', bonusXp: 50, rankWeight: 2),
  gold(label: 'Gold', bonusXp: 100, rankWeight: 3),
  platinum(label: 'Platinum', bonusXp: 200, rankWeight: 4);

  final String label;
  final int bonusXp;
  final int rankWeight;

  const BadgeTier({
    required this.label,
    required this.bonusXp,
    required this.rankWeight,
  });
}

/// Static definition of an achievement badge in the catalogue.
class BadgeDefinition extends Equatable {
  final String id;
  final String name;
  final String description;
  final BadgeCategory category;
  final BadgeTier tier;
  final int targetValue;
  final IconData icon;

  const BadgeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.tier,
    required this.targetValue,
    required this.icon,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    category,
    tier,
    targetValue,
    icon,
  ];
}
