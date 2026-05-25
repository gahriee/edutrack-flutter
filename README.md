# 📚 EduTrack — Student Attendance System

A cross-platform student attendance management app built with **Flutter**, **Firebase**, and **Riverpod**. Designed for professors to manage classes, sections, students, and daily attendance records — all from a single codebase targeting **iOS** and **Android**.

---

## ✨ Features

- **Authentication** — Email/password registration and login via Firebase Auth
- **Class Management** — Create, view, and delete classes with subject tagging
- **Section Management** — Organize classes into sections with cascade-safe deletion
- **Student Library** — Global student pool with search, create, and CSV import
- **Attendance Tracking** — Per-student daily status marking (Present / Absent / Late) with date navigation
- **CSV Export** — Export attendance records for any section and date
- **Real-Time Sync** — Firestore-powered live data streams across all screens
- **Offline Support** — Built-in Firestore offline persistence on mobile
- **Dark Mode** — Automatic light/dark theme following system preference

---

## 🏗️ Architecture

**Pattern:** MVVM + Repository

```
┌─────────────────────────────────────────────────┐
│                    Views                         │
│   (Presentation only — reads providers,          │
│    calls ViewModel methods)                      │
├─────────────────────────────────────────────────┤
│                  ViewModels                      │
│   (UI logic — loading states, form validation,   │
│    error handling)                                │
├─────────────────────────────────────────────────┤
│                  Providers                       │
│   (Riverpod wiring — exposes streams and         │
│    ViewModels to the widget tree)                 │
├─────────────────────────────────────────────────┤
│                 Repository                       │
│   (Firestore CRUD, Firebase Auth,                │
│    CSV import/export)                             │
├─────────────────────────────────────────────────┤
│                   Models                         │
│   (Immutable data classes via freezed)            │
└─────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # Entry point
├── app/
│   ├── app.dart                       # MaterialApp + ProviderScope root
│   ├── router.dart                    # GoRouter (auth gate + all routes)
│   └── theme.dart                     # Light + Dark themes (Material 3)
├── models/
│   └── models.dart                    # Data classes (freezed + json_serializable)
├── repositories/
│   └── attendance_repository.dart     # Firestore CRUD, Auth, CSV
├── providers/
│   └── providers.dart                 # Riverpod provider declarations
├── viewmodels/
│   ├── auth_viewmodel.dart
│   ├── dashboard_viewmodel.dart
│   ├── class_detail_viewmodel.dart
│   ├── section_detail_viewmodel.dart
│   └── students_viewmodel.dart
├── views/
│   ├── auth/
│   │   └── auth_screen.dart           # Login + Register tabs
│   ├── dashboard/
│   │   └── dashboard_screen.dart      # Class grid
│   ├── classes/
│   │   └── class_detail_screen.dart   # Sections list
│   ├── sections/
│   │   └── section_detail_screen.dart # Students + Attendance
│   ├── students/
│   │   ├── students_library_screen.dart
│   │   ├── create_student_sheet.dart
│   │   └── add_student_to_section_sheet.dart
│   └── profile/
│       └── profile_screen.dart
├── components/
│   ├── floating_action_button.dart
│   ├── empty_state_view.dart
│   ├── auth_text_field.dart
│   └── attendance_status_picker.dart
└── test/
    ├── unit/                          # ViewModel + Repository tests
    └── widget/                        # Widget tests
```

---

## 📊 Data Models

| Model | Key Fields | Firestore Collection |
|-------|-----------|---------------------|
| **Professor** | id, name, email | `/professors/{uid}` |
| **SchoolClass** | id, name, subject, professorId | `/classes/{classId}` |
| **Section** | id, name, classId, studentIds | `/sections/{sectionId}` |
| **Student** | id, firstName, lastName, studentNumber, email | `/students/{studentId}` |
| **AttendanceRecord** | id, sectionId, studentId, date, status | `/attendance_records/{recordId}` |

### Attendance Status

| Status | Color | Icon |
|--------|-------|------|
| ✅ Present | Green (`#16A34A`) | `check_circle_rounded` |
| ❌ Absent | Red (`#DC2626`) | `cancel_rounded` |
| 🕐 Late | Amber (`#D97706`) | `schedule_rounded` |

---

## 🎨 Design System

Material 3 with a custom academic-themed color palette:

| Token | Light Mode | Dark Mode |
|-------|-----------|-----------|
| Primary | `#2563EB` (Blue 600) | `#3B82F6` (Blue 500) |
| Secondary | `#0EA5E9` (Sky 500) | `#38BDF8` (Sky 400) |
| Surface | `#FFFFFF` | `#1E293B` (Slate 800) |
| Background | `#F1F5F9` (Slate 100) | `#0F172A` (Slate 900) |
| Error | `#DC2626` (Red 600) | `#F87171` (Red 400) |

Theme mode follows the device system setting automatically.

---

## 🔗 Navigation

**Package:** `go_router` with `StatefulShellRoute` for bottom navigation.

```
/auth                    → AuthScreen (Login / Register)
/                        → DashboardScreen (Class Grid)
  /classes/:classId      → ClassDetailScreen (Sections)
    /sections/:sectionId → SectionDetailScreen (Attendance)
/students                → StudentsLibraryScreen
/profile                 → ProfileScreen
```

Auth gate redirect ensures unauthenticated users are routed to `/auth`.

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter 3.41.1 (Dart 3.11.0) |
| Backend | Firebase (Auth + Cloud Firestore) |
| State Management | Riverpod (`flutter_riverpod`) |
| Navigation | GoRouter (`go_router`) |
| Models | Freezed + JSON Serializable |
| CSV | `csv` package |
| Build Tools | `build_runner` |

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** 3.41.1+ (stable channel)
- **Dart SDK** 3.11.0+
- **Firebase project** with Auth and Firestore enabled
- **Android Studio** (for Android) or **Xcode** (for iOS on macOS)

### Setup

```bash
# 1. Clone the repository
git clone <repo-url>
cd EduTrack

# 2. Install FlutterFire CLI and configure Firebase
dart pub global activate flutterfire_cli
flutterfire configure

# 3. Install dependencies
flutter pub get

# 4. Generate freezed + riverpod code
dart run build_runner build --delete-conflicting-outputs

# 5. Run the app
flutter run                # Android (debug)
flutter run --release      # iOS (direct install to device)
```

### Verify Environment

```bash
flutter doctor
```

Expected output:
```
[✓] Flutter (Channel stable, 3.41.1)
[✓] Android toolchain
[✓] Xcode - develop for iOS and macOS
[✓] Android Studio
[✓] Connected device
```

---

## 📱 Platform Requirements

### Android

| Requirement | Value |
|-------------|-------|
| `minSdkVersion` | API 24 (Android 7.0) |
| `targetSdkVersion` | 36 (Android 15) |
| Android Studio | Hedgehog (2023.1)+ |
| JDK | 17 |

### iOS

| Requirement | Value |
|-------------|-------|
| Deployment Target | iOS 13+ |
| macOS | Ventura (13)+ |
| Xcode | Latest stable |
| Distribution | Direct device install (Free Apple ID) |

> ⚠️ **iOS builds require a Mac.** With a free Apple ID, the app certificate expires every 7 days — simply re-run `flutter run --release` to reinstall.

---

## 🗑️ Deletion Cascade Rules

```
deleteClass(classId)
  └── deletes all Sections where classId matches
        └── deletes all AttendanceRecords for each section

deleteSection(sectionId)
  └── deletes all AttendanceRecords for that section

removeStudentFromSection(studentId, sectionId)
  └── removes studentId from section.studentIds array
  └── deletes AttendanceRecords for (studentId, sectionId)
  └── student document remains in /students collection
```

All cascades are executed as **Firestore batch writes** for atomicity.

---

## 📄 License

This project is for educational purposes.
