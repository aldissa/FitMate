# FitMate (`fit_mate`)

**One app. Your entire fitness journey.**

All-in-one fitness companion built with Flutter: workout schedule, exercise guide, checklist, rest timer, and an AI Coach.

## Tema dan alasan

Tema: **fitness companion**. Informasi latihan, jadwal, pencatatan, dan nutrisi biasanya tersebar di banyak aplikasi, sehingga sulit menjaga konsistensi. FitMate menyatukannya dalam satu aplikasi. Tema ini juga cocok dengan tiga jenis data tugas: jadwal (data utama), checklist (data aksi), dan tips (data informasi).

## Pemetaan tiga jenis data

| Jenis data | Model | Contoh |
|---|---|---|
| Data utama | `WorkoutSchedule` | Jadwal latihan per hari dan kategori (Strength, Cardio, Mobility) |
| Data aksi | `WorkoutTask` | Aktivitas yang bisa dicentang (workout, hidrasi, nutrisi, recovery) |
| Data informasi | `FitnessTip` | Artikel edukasi fitness |

## Fitur buatan sendiri: Fitness Tips

Halaman dengan `FitnessTipRepository` dan `FitnessTipsViewModel` sendiri, dibuka dari tab AI Coach. Isinya artikel yang bisa difilter per kategori, dengan loading dan error state. Dari halaman ini juga ada AI Workout Plan yang berstatus draft sampai disetujui pengguna.

## Arsitektur

```
lib/
├── main.dart, app.dart
├── config/dependencies.dart        # MultiProvider (Service + Repository)
├── domain/models/                  # WorkoutSchedule, WorkoutTask, FitnessTip, ...
├── data/
│   ├── services/                   # FitMateService (Future.delayed), GeminiService
│   └── repositories/               # WorkoutSchedule/Task, FitnessTip, Gemini, Session
└── ui/
    ├── core/ (theme, widgets)  shell/  home/  workout/  checklist/  ai_coach/  fitness_tips/
test/ui/fitness_tips/fitness_tips_view_model_test.dart
```

View -> ViewModel (`ChangeNotifier`, `isLoading`, `error`, `load()`) -> Repository -> Service. View memakai `ListenableBuilder` dan `context.read()`. `WorkoutTaskRepository` memakai `ChangeNotifier` sehingga centang di Checklist langsung tampil di Beranda dan badge.

Catatan: `GeminiService` masih berisi balasan contoh. API key tidak boleh ditanam di aplikasi; integrasi produksi memakai Firebase AI Logic atau backend proxy.

## Menjalankan

```
flutter pub get
flutter run
flutter test
```

## Screenshot

### Beranda

| Belum semua tugas selesai | Semua tugas selesai |
|---|---|
| <img src="screenshots/01-home-incomplete.png" width="260" alt="Beranda dengan tugas belum selesai"> | <img src="screenshots/02-home-complete.png" width="260" alt="Beranda dengan semua tugas selesai"> |

### Workout

| Strength | Cardio | Mobility |
|---|---|---|
| <img src="screenshots/03-workout-strength.png" width="260" alt="Kategori workout Strength"> | <img src="screenshots/04-workout-cardio.png" width="260" alt="Kategori workout Cardio"> | <img src="screenshots/05-workout-mobility.png" width="260" alt="Kategori workout Mobility"> |

**Detail latihan**

<img src="screenshots/06-exercise-detail.png" width="360" alt="Detail latihan Jump Rope">

### Daily Tasks

<img src="screenshots/07-daily-tasks.png" width="360" alt="Halaman Daily Protocol">

### AI Coach

<img src="screenshots/08-ai-coach.png" width="360" alt="Halaman AI Coach">

### Tips & Plan

| AI 7-day plan | Edit plan | Tip detail |
|---|---|---|
| <img src="screenshots/09-tips-plan.png" width="260" alt="AI 7-day plan"> | <img src="screenshots/10-edit-plan.png" width="260" alt="Bottom sheet edit plan"> | <img src="screenshots/11-tip-detail.png" width="260" alt="Detail fitness tip"> |

## Hasil `flutter test`

```
(tempel output flutter test di sini)
```
