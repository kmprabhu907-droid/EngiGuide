# EngiGuide – Engineering Student Guidance Platform

**Designed & Developed by KM Prabhu**

EngiGuide is a cross-platform Android and Web companion built with **Flutter 3.50.3** and **Dart 3.14.3** to help B.Tech / B.E. engineering students unify daily campus execution, college discovery, core subject learning, and placement readiness.

- **Live Web App (GitHub Pages)**: https://kmprabhu907-droid.github.io/engiguide-flutter/
- **Repository**: https://github.com/kmprabhu907-droid/engiguide-flutter
- **Mini Project Report (PDF)**: [report/EngiGuide_Mini_Project_Report.pdf](report/EngiGuide_Mini_Project_Report.pdf)

---

## Implemented Modules

- **Today Dashboard (`Today`)**: Adaptive daily view displaying the current/next class, inline one-tap attendance controls (with class start-time guard), chronological daily agenda, upcoming/overdue deadlines, compact attendance gauge, Exam Sprint task card, and quick **Explore colleges** shortcut.
- **Planner Hub (`Planner`)**:
  - **Timetable Manager**: Weekly recurring schedules, date-specific room changes & cancellations, **On-Device ML Kit OCR** screenshot import (`TimetableOcrParser`), and privacy-stripped JSON timetable export/import (`TimetableSharingService`).
  - **One-Tap Delta Attendance Tracker**: Preserves student-entered historical baselines, prevents double-taps, supports corrections (`Present` / `Absent` / `Cancelled`), and computes classes needed or safely skippable against target percentage.
  - **Deadlines & Exam Sprint**: Assignment/Lab/Exam tracking plus an automated daily topic-budget revision planner with missed-day and date-change rebalancing.
  - **Smart Local Reminders**: On-device Android notifications (`flutter_local_notifications` + timezone support) with deep-link navigation back to the target deadline or revision task.
  - **CGPA / SGPA Calculator**: Weighted credit calculations, percentage conversion (`CGPA * 9.5`), and target next-semester SGPA simulator.
- **College Explorer (`Colleges`)**: Search, filter (28 States + 8 UTs, Institute Type, Tier, Branch, Exam), sort (Rank, Package, ROI), and compare up to 3 institutes across **240 Indian engineering colleges** (IITs, NITs, IIITs, GFTIs, State Government, Private).
- **Learn Hub (`Learn`)**: 40 engineering branch guides, semester syllabus tracker, multi-language DSA tracker (`Python`, `C`, `C++`, `Java`), timed MCQ quizzes across 12 categories with weak-topic detection (`avg < 55%`), and an AI Tutor client interface.
- **Career Hub (`Career`)**: Deterministic skill-gap engine (`CareerActionEngine`), 16 careers, 34 skills, 12 project guides, interactive roadmaps, Career OS analytics, and a client-side 6-template vector **PDF Resume Studio** (`pdf` + `printing`).

---

## Tech Stack

- **Frontend / UI**: Flutter `3.50.3`, Dart `3.14.3`, Material 3 with custom editorial theme tokens (`EngiPalette`), responsive layouts for mobile (`390×844`) and desktop/web (`1440×900`).
- **State Management**: `provider` (`18` `ChangeNotifier` providers).
- **Backend & Storage**: Firebase Authentication (Email/Password & Google Sign-In), Cloud Firestore, Firebase Storage (`firestore.rules` & `storage.rules`), plus user-scoped offline `SharedPreferences` storage.
- **On-Device & Export Packages**: `google_mlkit_text_recognition`, `flutter_local_notifications`, `share_plus`, `file_picker`, `pdf`, `printing`, `fl_chart`, `flutter_markdown`.

---

## Running Locally

```bash
flutter pub get
flutter test
flutter run -d chrome
```
