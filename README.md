# EduNest (SDG 4: Quality Education)

**Course:** ISB26603 – Mobile and Ubiquitous Computing (UniKL MIIT)  
**Theme:** Empowering Sustainable Futures — **UN SDG 4: Quality Education**

EduNest is an Android mobile application built with **Flutter / Dart** and **SQLite** to help students calculate their GPA, plan weekly study hours, check scholarship eligibility, discover free readable textbooks via the Open Library API, and export PDF academic reports.

---

## Features

### User Module
- **Info & Learning Resources (`Info` tab):** Displays SDG 4 overview and offline learning resources loaded from SQLite. Tapping the EduNest logo opens a top navigation bar that leads to the admin area and Settings.
- **Free Books Finder (`Books` tab):** Searches free educational books live using the **Open Library REST API**, includes quick topic filters (`Cybersecurity`, `Mobile Computing`, `Artificial Intelligence`, `Mathematics`, `Python`, `Study Skills`), shows a book summary dialog, and opens online readable books via `url_launcher`.
- **GPA & Study Calculator (`Calculate` tab):** Enter student details and dynamic subject rows (credits + grades) to calculate GPA, recommended weekly study hours, and scholarship/aid eligibility, with full input validation and error messages. The app asks before replacing a semester that is already saved, and before resetting a form that has been changed.
- **Academic Result & PDF Export:** Displays calculated GPA, credits, study plan, and recommendations, with an option to **export a formatted PDF report** (`pdf` + `printing`).
- **Settings (Info page: tap the logo, then `Settings`):** No login needed. Choose Light, Dark or the phone's own setting, choose Normal or Large text, pick a faint background pattern for the student pages (None, Geometry, Circles and Stripes, Circuit), and save optional details that fill in the calculator. Choices are kept with `shared_preferences`.

### Admin Module
- **Admin Login (Info page: tap the logo, then `Admin Login`):** Opens as a separate full-screen area with a green "Back to main page" bar. Authenticated with **SHA-256** hashed passwords stored in SQLite (`crypto`) and parameterized queries to prevent SQL injection. Three failed attempts lock the login for 15 seconds.
  - Default demo credentials: `admin` / `admin123`
- **Admin Dashboard (Full CRUD):**
  - View, edit (`UPDATE`), and delete (`DELETE`) submitted student calculation records, including the subjects, credits and grades. Eligibility is set from the GPA automatically.
  - Add manually, edit, delete, or **import books directly from the Open Library API** into SQLite `learning_resources`.
  - **Export Summary PDF** containing all student records, or only the searched ones.
  - Return to the main page and stay logged in, or log out to clear the session.

---

## Database Schema (SQLite — 4 Related Tables)

- `admins` — Admin login accounts (`admin_id`, `username`, `password_hash`, `full_name`)
- `students` — Student profiles (`student_id`, `name`, `student_code`, `education_level`, `created_at`)
- `academic_records` — GPA & study calculations (`record_id`, `student_id` FK → `students`, `semester`, `subjects_summary`, `total_subjects`, `total_credits`, `calculated_gpa`, `recommended_hours`, `eligibility_status`, `created_at`)
- `learning_resources` — Curated & API-imported study resources (`resource_id`, `admin_id` FK → `admins`, `title`, `author`, `category`, `description`, `resource_url`, `created_at`)

---

## Project Structure

```text
.
├── android/                        # Android platform configuration
├── assets/icon/                    # EduNest launcher icon images
├── docs/
│   ├── EduNest_Design_Pack.md      # Concept, SDG 4 alignment, user flow, ERD, implementation & references
│   ├── EduNest_Wireframes.html     # 7 annotated low-fidelity wireframes
│   └── Submission_Checklist.md     # Screenshots, video script & submission items
├── lib/
│   ├── database/                   # SQLite helper (4 tables + CRUD + SHA-256)
│   ├── models/                     # Admin, Student, AcademicRecord, LearningResource models, AdminSession & AppSettings
│   ├── screens/                    # 7 app screens, plus AdminPortalScreen that holds the 2 admin screens
│   ├── services/                   # Open Library API service & PDF export service
│   ├── theme/                      # AppColors (light and dark sets) & app themes
│   ├── utils/                      # Shared rules (eligibility, CGPA, Student ID, links)
│   ├── widgets/                    # EduNest logo, gradient bar, background patterns, input style & dialog helper
│   └── main.dart                   # App entry point & bottom navigation shell
├── test/                           # Widget and database tests
└── pubspec.yaml                    # Flutter dependencies
```

---

## How to Run

1. Make sure **Flutter SDK** and an **Android emulator or physical device** are set up.
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```
4. Run the tests:
   ```bash
   flutter test
   ```

---

## Tech Stack

- **Framework:** Flutter / Dart (Android)
- **Database:** SQLite (`sqflite`, `path`)
- **Networking / API:** Open Library REST API (`http`, `url_launcher`)
- **PDF Generation:** `pdf`, `printing`
- **Security:** `crypto` (SHA-256 password hashing)
- **Settings:** `shared_preferences` (saved choices), `package_info_plus` (app version)
- **Design:** Emerald gradient for student screens, navy for admin screens, red only for errors, delete and reset
