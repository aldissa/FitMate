/// Simulates a remote server. Every call waits with `Future.delayed()` and
/// returns raw JSON maps; the repositories turn them into models.
class FitMateService {
  static const Duration _latency = Duration(milliseconds: 600);

  Future<List<Map<String, dynamic>>> fetchSchedules() async {
    await Future<void>.delayed(_latency);
    return _schedules;
  }

  Future<List<Map<String, dynamic>>> fetchTasks() async {
    await Future<void>.delayed(_latency);
    return _tasks;
  }

  Future<List<Map<String, dynamic>>> fetchTips() async {
    await Future<void>.delayed(_latency);
    return _tips;
  }

  // ---- Sample data ---------------------------------------------------------

  static const List<Map<String, dynamic>> _schedules = [
    {
      'id': 's1',
      'title': 'Full Body Strength',
      'category': 'strength',
      'day_label': 'Today',
      'time_label': '18:00',
      'duration_minutes': 45,
      'kcal': 320,
      'exercise_count': 4,
      'level': 'Intermediate',
      'is_today': true,
    },
    {
      'id': 's2',
      'title': 'Upper Body Hypertrophy',
      'category': 'strength',
      'day_label': 'Tomorrow',
      'time_label': '18:00',
      'duration_minutes': 50,
      'kcal': 380,
      'exercise_count': 6,
      'level': 'Intermediate',
    },
    {
      'id': 's3',
      'title': 'Lower Body Compound',
      'category': 'strength',
      'day_label': 'Thu',
      'time_label': '18:00',
      'duration_minutes': 55,
      'kcal': 420,
      'exercise_count': 5,
      'level': 'Advanced',
    },
    {
      'id': 's4',
      'title': 'Zone 2 Base Run',
      'category': 'cardio',
      'day_label': 'Tomorrow',
      'time_label': '06:30',
      'duration_minutes': 40,
      'kcal': 360,
      'exercise_count': 1,
      'level': 'Beginner',
    },
    {
      'id': 's5',
      'title': 'Rowing Intervals',
      'category': 'cardio',
      'day_label': 'Fri',
      'time_label': '07:00',
      'duration_minutes': 30,
      'kcal': 300,
      'exercise_count': 2,
      'level': 'Intermediate',
    },
    {
      'id': 's6',
      'title': 'Hip & Spine Mobility Flow',
      'category': 'mobility',
      'day_label': 'Today',
      'time_label': '20:30',
      'duration_minutes': 20,
      'kcal': 90,
      'exercise_count': 3,
      'level': 'Beginner',
      'is_today': true,
    },
  ];

  static const List<Map<String, dynamic>> _tasks = [
    {
      'id': 't1',
      'title': 'Full Body Strength Session',
      'subtitle': 'Strength · 45 min',
      'type': 'workout',
      'schedule_id': 's1',
    },
    {
      'id': 't2',
      'title': 'Drink 800 ml Electrolytes',
      'subtitle': 'Target: 2.5 L total',
      'type': 'hydration',
    },
    {
      'id': 't3',
      'title': 'Take Whey Protein Shake',
      'subtitle': 'Post-workout · 30 g',
      'type': 'nutrition',
    },
    {
      'id': 't4',
      'title': 'Foam Roll Calves & Quads',
      'subtitle': 'Recovery · 10 min',
      'type': 'recovery',
    },
    {
      'id': 't5',
      'title': 'Morning Hydration 500 ml',
      'subtitle': 'Hydration',
      'type': 'hydration',
      'is_done': true,
      'completed_at_label': '07:15',
    },
    {
      'id': 't6',
      'title': 'Oats & Whey Breakfast',
      'subtitle': 'Nutrition',
      'type': 'nutrition',
      'is_done': true,
      'completed_at_label': '07:40',
    },
    {
      'id': 't7',
      'title': 'Morning Mobility Flow',
      'subtitle': 'Mobility · 10 min',
      'type': 'recovery',
      'is_done': true,
      'completed_at_label': '06:50',
    },
  ];

  static const List<Map<String, dynamic>> _tips = [
    {
      'id': 'tip-rep-ranges',
      'title': 'Hypertrophy vs Strength: Rep Ranges Explained',
      'category': 'Workout',
      'description':
          'Sets of 6 to 12 reps are a reliable zone for building muscle; heavier, lower-rep sets favor strength.',
      'content':
          'Muscle growth responds to hard sets taken close to failure, and that can happen across a wide range of reps. '
              'Most people build muscle efficiently with sets of 6 to 12 reps because the loads are heavy enough to be productive and light enough to repeat with good form.\n\n'
              'Strength is trained more specifically with heavier loads in the 1 to 5 rep range. You still build some muscle there, but total volume is harder to accumulate.\n\n'
              'A simple approach: pick a main lift for heavy work, then use 6 to 12 reps for your assistance exercises.',
    },
    {
      'id': 'tip-protein',
      'title': 'Protein Timing Without the Stress',
      'category': 'Nutrition',
      'description':
          'Your daily total matters more than the exact minute you eat. Spread it across meals.',
      'content':
          'For most active people, hitting a daily protein target matters far more than a narrow post-workout window. '
              'Spreading protein across three or four meals makes it easier to reach the total and keeps each meal filling.\n\n'
              'Good sources include eggs, fish, poultry, tofu, tempeh, dairy and legumes. A shake is convenient, not required.\n\n'
              'Targets here are estimates for general fitness, not medical or dietary advice.',
    },
    {
      'id': 'tip-rest-days',
      'title': 'Why Rest Days Build Muscle',
      'category': 'Recovery',
      'description':
          'Training is the stimulus. Adaptation happens while you recover, so plan it like a workout.',
      'content':
          'Each hard session creates fatigue that has to clear before you can perform well again. '
              'Sleep, food and a spacing of hard sessions let your body rebuild slightly stronger.\n\n'
              'If your warm-up weights feel heavy for several sessions in a row, add an easy day or trim a set from each exercise for a week.\n\n'
              'Light walking or mobility work on rest days is fine and often helps you feel better.',
    },
    {
      'id': 'tip-brace',
      'title': 'Brace Before You Lift',
      'category': 'Technique',
      'description':
          'A deep belly breath and a firm core make your spine a stable base for heavy compound lifts.',
      'content':
          'Before a squat, deadlift or press, take a breath into your belly rather than your chest, then tighten your abs as if preparing for a light punch. '
              'Hold that tension through the hardest part of the rep and breathe out near the top.\n\n'
              'Practice with an empty bar so the pattern feels automatic before the weight gets heavy.',
    },
    {
      'id': 'tip-consistency',
      'title': 'Consistency Beats Intensity',
      'category': 'Lifestyle',
      'description':
          'Three average sessions a week for a year outperform a perfect month followed by burnout.',
      'content':
          'The plan you can keep doing is the plan that works. Choose a schedule that fits the rest of your week, and make the minimum version small enough that you will do it on a bad day.\n\n'
              'A 20 minute session still counts. Tracking your streak in the checklist makes the habit visible.',
    },
    {
      'id': 'tip-hydration',
      'title': 'Hydration Basics for Training Days',
      'category': 'Nutrition',
      'description':
          'Sip steadily through the day instead of catching up all at once before a workout.',
      'content':
          'Aim to start your session already hydrated: drink water through the morning and a glass about an hour before training. '
              'During longer or hotter sessions, take small sips between sets.\n\n'
              'Pale yellow urine is a simple, rough guide. Individual needs vary with body size, climate and sweat rate.',
    },
  ];
}
