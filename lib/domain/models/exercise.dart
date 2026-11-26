import 'package:flutter/material.dart';
import 'workout_schedule.dart';

enum Difficulty {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const Difficulty(this.label);
  final String label;
}

class Exercise {
  final String id;
  final String name;
  final WorkoutCategory category;
  final String muscleGroup;
  final String movementType;
  final String equipment;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final Difficulty difficulty;
  final List<String> steps;
  final String commonMistake;
  final String safetyTip;
  final int defaultSets;
  final IconData icon;
  final bool featured;
  final String? imageUrl;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.muscleGroup,
    required this.movementType,
    required this.equipment,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.difficulty,
    required this.steps,
    required this.commonMistake,
    required this.safetyTip,
    required this.icon,
    this.defaultSets = 3,
    this.featured = false,
    this.imageUrl,
  });
}
