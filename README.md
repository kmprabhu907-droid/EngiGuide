# EngiGuide: The Student Engineering Companion

**Mini Project — Department of Computer Science & Engineering (Data Science)**  
**Ballari Institute of Technology & Management (BITM), Ballari**  
*(Autonomous Institute under Visvesvaraya Technological University, Belagavi | 2026–2027)*

- **Live Web App (GitHub Pages)**: https://kmprabhu907-droid.github.io/EngiGuide/ *(case-sensitive path: `EngiGuide`)*
- **GitHub Repository**: https://github.com/kmprabhu907-droid/EngiGuide
- **Mini Project Report (PDF — Direct Open)**: https://kmprabhu907-droid.github.io/EngiGuide/report/EngiGuide_Mini_Project_Report.pdf
- **Mini Project Report (GitHub View / Raw Download)**: [View on GitHub](report/EngiGuide_Mini_Project_Report.pdf) · [Direct Download](https://github.com/kmprabhu907-droid/EngiGuide/raw/main/report/EngiGuide_Mini_Project_Report.pdf)

---

## Project Team & Guidance

### Project Associates

| Name | USN |
| :--- | :--- |
| **K. M. Prabhu** | `3BR24CD039` |
| **L. Ullas Chouhan** | `3BR24CD048` |
| **Shoyab Akthar** | `3BR25CD400` |
| **N Manikanta** | `3BR24CD066` |

- **Under the Guidance of**: **Mr Rakesh**, Project Guide, Dept. of CSE (Data Science), BITM, Ballari
- **Head of Department**: **Dr. Aradhana D**
- **Principal**: **Dr. Yadavalli Basavaraj**

---

## Output Screenshots

### Login Screen (`Figure 7.1` in Report)
![Login Screen](screenshots/login_screen.jpg)

### Today Dashboard
![Today Dashboard](screenshots/today_dashboard.jpg)

### Planner Dashboard
![Planner Dashboard](screenshots/planner_dashboard.jpg)

### College Explorer (`Figure 7.2` in Report)
![College Explorer](screenshots/college_explorer.jpg)

### Learn Dashboard (`Figure 7.3` in Report)
![Learn Dashboard](screenshots/learn_dashboard.jpg)

### Practice and Quizzes (`Figure 7.4` in Report)
![Practice and Quizzes](screenshots/practice_and_quizzes.jpg)

### Career Dashboard (`Figure 7.5` in Report)
![Career Dashboard](screenshots/career_dashboard.jpg)

### Placement Preparation Hub (`Figure 7.6` in Report)
![Placement Preparation Hub](screenshots/placement_preparation_hub.jpg)

### Top Company Placement Guides (`Figure 7.7` in Report)
![Top Company Placement Guides](screenshots/top_company_placement_guides.jpg)

*(Additional Today browser & desktop captures are also archived in [screenshots/](screenshots/).)*

---

## Implemented Modules

- **Today Dashboard (`Today`)**: Adaptive daily workspace displaying the current/next class, inline one-tap attendance controls (with class start-time guard), chronological daily agenda, upcoming/overdue deadlines, compact attendance gauge, Exam Sprint task card, and quick **Explore colleges** shortcut.
- **Planner Hub (`Planner`)**:
  - **Timetable Manager**: Weekly recurring schedules, date-specific room changes & cancellations, **On-Device ML Kit OCR** screenshot import (`TimetableOcrParser`), and privacy-stripped JSON timetable export/import (`TimetableSharingService`).
  - **One-Tap Delta Attendance Tracker**: Preserves student-entered historical baselines, prevents double-taps, supports corrections (`Present` / `Absent` / `Cancelled`), and computes classes needed or safely skippable against target percentage.
  - **Deadlines & Exam Sprint**: Assignment/Lab/Exam tracking plus an automated daily topic-budget revision planner with missed-day and date-change rebalancing.
  - **Smart Local Reminders**: On-device Android notifications (`flutter_local_notifications` + timezone support) with deep-link navigation back to the target deadline or revision task.
  - **CGPA / SGPA Calculator**: Weighted credit calculations, percentage conversion (`CGPA * 9.5`), and target next-semester SGPA simulator.
- **College Explorer (`Colleges`)**: Search, filter (28 States + 8 UTs, Institute Type, Tier, Branch, Exam), sort (Rank, Package, ROI), and compare up to 3 institutes across **240 Indian engineering colleges** (IITs, NITs, IIITs, GFTIs, State Government, Private).
- **Learn Hub (`Learn`)**: 40 engineering branch guides, semester syllabus tracker, multi-language DSA tracker (`Python`, `C`, `C++`, `Java`), timed MCQ quizzes across 12 categories with weak-topic detection (`avg < 55%`), and an AI Tutor client interface.
- **Career Hub (`Career`)**: Deterministic skill-gap engine (`CareerActionEngine`), 16 careers, 34 skills, 12 project guides, interactive roadmaps, Career OS analytics, Placement Preparation Hub, and a client-side 6-template vector **PDF Resume Studio** (`pdf` + `printing`).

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
