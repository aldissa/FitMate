class WeekBar {
  final double height; // 0..1
  final bool done;

  const WeekBar({required this.height, required this.done});
}

/// Placeholder numbers for nutrition, recovery and consistency until the
/// Nutrition and Recovery trackers (PRD phase 4) exist.
class DailyStats {
  final int calorieIntake;
  final int calorieTarget;
  final int carbsGrams;
  final int proteinGrams;
  final int proteinTarget;
  final int fatGrams;
  final double sleepHours;
  final double hydrationLiters;
  final double hydrationTargetLiters;
  final int plannedDays;
  final int baseLoggedDays;

  const DailyStats({
    required this.calorieIntake,
    required this.calorieTarget,
    required this.carbsGrams,
    required this.proteinGrams,
    required this.proteinTarget,
    required this.fatGrams,
    required this.sleepHours,
    required this.hydrationLiters,
    required this.hydrationTargetLiters,
    required this.plannedDays,
    required this.baseLoggedDays,
  });
}

const DailyStats kDemoDailyStats = DailyStats(
  calorieIntake: 1450,
  calorieTarget: 2000,
  carbsGrams: 160,
  proteinGrams: 140,
  proteinTarget: 165,
  fatGrams: 48,
  sleepHours: 7.8,
  hydrationLiters: 2.1,
  hydrationTargetLiters: 3.5,
  plannedDays: 5,
  baseLoggedDays: 4,
);
