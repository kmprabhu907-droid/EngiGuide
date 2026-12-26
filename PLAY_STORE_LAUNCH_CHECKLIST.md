# EngiGuide - Play Store Launch Checklist & Console Setup Guide

## 1. App Configuration Summary

- **App Name**: EngiGuide
- **Application ID**: `com.example.engiguide`
- **Version Name**: `1.0.0`
- **Version Code**: `1`
- **Developer Credit**: `Designed & Developed by KM Prabhu`

---

## 2. Play Store Reviewer App Access Instructions

Google Play Console requires review instructions if the app requires sign-in.

* **Access Credentials for Reviewers**:
  * **Test Account Email**: `<configured-in-play-console-app-access>`
  * **Test Account Password**: `<configured-in-play-console-app-access>`
* **Guest Mode Option**: Reviewers can also tap *"Continue as Guest"* on the login screen to access the app immediately without credentials.

---

## 3. Play Store Data Safety Questionnaire Mapping

| Data Type | Collected? | Shared? | Purpose | Optional/Required | Encrypted in Transit? | User Deletion? |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Name** | Yes | No | Personalization & Account | Required | Yes (TLS/HTTPS) | Yes |
| **Email Address** | Yes | No | Auth & Account Management | Required | Yes (TLS/HTTPS) | Yes |
| **Academic Details** (Branch, Semester) | Yes | No | Recommendation Engine | Required | Yes (TLS/HTTPS) | Yes |
| **Learning & Quiz Progress** | Yes | No | Progress Tracking | Required | Yes (TLS/HTTPS) | Yes |
| **Resume Data** | Yes | No | PDF Resume Generation | Optional | Yes (TLS/HTTPS) | Yes |

---

## 4. Content Rating Questionnaire Guide

* **Violence**: No
* **Sexuality / Explicit Content**: No
* **User-Generated Content**: No public forums or social feeds.
* **Location Sharing**: No
* **Digital Purchases**: Optional subscription/upgrade UI included (no real money processing in demo mode).
* **Expected Rating**: Everyone (E) / 3+.

---

## 5. Initial Release Notes (Version 1.0.0)

**EngiGuide Version 1.0.0 — Your AI Engineering Companion**

Welcome to EngiGuide!
- **AI Tutor & Guided Learning Modes**: Study Mode, Exam Mode (2-20 marks), Coding Mode, and Mock Technical Interviews.
- **Personalized Student Engine**: Daily agenda and "Your Next Best Action" recommendations.
- **Practice & Adaptive Quizzes**: Quizzes across DSA, DBMS, OS, Computer Networks, AI/ML, and Aptitude with weakness detection.
- **Connected Career Roadmaps**: Interactive career milestones for Software Engineer, Data Scientist, AI Engineer, Cloud, and Data Analyst.
- **Resume Studio**: ATS-friendly mobile resume builder with PDF export.
- **Engineering Tools**: Integrated CGPA/SGPA Calculator and Attendance Target Tracker.
