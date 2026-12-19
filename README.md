# EduNest (SDG 4: Quality Education)

**Course:** ISB26603 – Mobile and Ubiquitous Computing (UniKL MIIT)  
**Theme:** Empowering Sustainable Futures — **UN SDG 4: Quality Education**

EduNest is an Android mobile application built with **Flutter / Dart** and **SQLite** to help students calculate their GPA, plan weekly study hours, check scholarship eligibility, discover free readable textbooks via the Open Library API, and export PDF academic reports.

---

## Features

### User Module
- **Info & Learning Resources (`Info` tab):** Displays SDG 4 overview and offline learning resources loaded from SQLite.
- **GPA & Study Calculator (`Calculate` tab):** Enter student details and dynamic subject rows (credits + grades) to calculate GPA, recommended weekly study hours, and scholarship/aid eligibility, with full input validation and error messages.
- **Academic Result & PDF Export:** Displays calculated GPA, credits, study plan, and recommendations, with an option to **export a formatted PDF report** (`pdf` + `printing`).
- **Free Books Finder (`Books API` tab):** Searches free educational books live using the **Open Library REST API**, includes quick topic filters (`Cybersecurity`, `Mobile Computing`, `Artificial Intelligence`, `Mathematics`, `Python`, `Study Skills`), shows a book summary dialog, and opens online readable books via `url_launcher`.

### Admin Module
- **Admin Login (`Admin` tab):** Authenticated with **SHA-256** hashed passwords stored in SQLite (`crypto`) and parameterized queries to prevent SQL injection.
  - Default demo credentials: `admin` / `admin123`
- **Admin Dashboard (Full CRUD):**
  - View, edit (`UPDATE`), and delete (`DELETE`) submitted student calculation records.
  - Add manually, edit, delete, or **import books directly from the Open Library API** into SQLite `learning_resources`.
  - **Export Summary PDF** containing all student records.
  - Securely log out back to the login screen.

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
├── docs/
│   ├── EduNest_Design_Pack.md      # Concept summary, SDG 4 alignment, user flow & ERD
│   └── EduNest_Wireframes.html     # 6 annotated low-fidelity wireframes
├── lib/
│   ├── database/                   # SQLite helper (4 tables + CRUD + SHA-256)
│   ├── models/                     # Admin, Student, AcademicRecord, LearningResource models
│   ├── screens/                    # 6 app screens (Info, Calculator, Result, Books API, Admin Login, Admin Dashboard)
│   ├── services/                   # Open Library API service & PDF export service
│   └── main.dart                   # App entry point & bottom navigation shell
├── test/                           # Widget tests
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

---

## Tech Stack

- **Framework:** Flutter / Dart (Android)
- **Database:** SQLite (`sqflite`, `path`)
- **Networking / API:** Open Library REST API (`http`, `url_launcher`)
- **PDF Generation:** `pdf`, `printing`
- **Security:** `crypto` (SHA-256 password hashing)
