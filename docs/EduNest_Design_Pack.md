# EduNest — System Design & UI/UX Blueprint (SDG 4: Quality Education)

**Course:** ISB26603 – Mobile and Ubiquitous Computing (UniKL MIIT)  
**Theme:** Empowering Sustainable Futures — **SDG 4: Quality Education**  
**App Name:** EduNest  
**Platform & Tech Stack:** Flutter / Dart (Android) + SQLite (`sqflite`) + Open Library REST API (`http`) + PDF Export (`pdf` / `printing`) + SHA-256 Hashing (`crypto`)  

---

## 0. Rubric Alignment Checklist (Target: Excellent 5/5 on Every Criterion)

| Rubric Criteria | Weight | How **EduNest** Meets "Excellent (5)" |
| :--- | :---: | :--- |
| **Concept Summary** | ×2 (10) | Full introduction, real student background/problem, EduNest solution, and clear mobile UX/UI design justifications (Section 1). |
| **SDG Alignment** | ×1 (5) | Directly addresses **SDG 4 (Quality Education — Targets 4.3, 4.4, 4.b)** with well-defined scope: GPA/study planning, scholarship eligibility guidance, and free open educational books. |
| **Structure & Layout** | ×1 (5) | Consistent 4-tab Material 3 bottom navigation, clear visual hierarchy, card-based sections, and clean form validation. |
| **UI Components** | ×2 (10) | Complete set of mobile UI components: AppBar headers, cards, text fields, dropdowns, dynamic subject rows, primary/secondary buttons, dialogs, SnackBars, search bar, and bottom navigation bar. |
| **Creativity** | ×1 (5) | Combines academic self-assessment (GPA + study hours + scholarship eligibility) with live Open Library book discovery, instant PDF study reports, and cybersecurity-aware SHA-256 admin authentication. |
| **Clarity of Wireframe (Annotation)** | ×2 (10) | 6 distinct annotated low-fidelity screens (exceeding the minimum of 4) with numbered callouts explaining each element's purpose and user flow role (Section 4 + `EduNest_Wireframes.html`). |
| **User Page** | ×2 (10) | All 4 core elements (**Info**, **Input**, **Calculation**, **Display Result**) + **2 Advanced Features** (**Open Library REST API** book search + **PDF Result Export**). |
| **Admin Page** | ×2 (10) | All 4 core elements (**Login**, **View All Data**, **Update & Delete**, **Logout**) + **2 Advanced Features** (**Import API Books to SQLite** + **Export All Records Summary PDF**), secured with SHA-256 password hashing. |
| **Database** | ×2 (10) | **4 related SQLite tables** (`admins`, `students`, `academic_records`, `learning_resources`) with PK/FK constraints and full **CRUD** (Create, Read, Update, Delete). |

---

## 1. Concept Summary & SDG 4 Alignment *(Report Section 1: Introduction)*

### 1.1 Introduction & Background
University and college students—especially those from lower-income backgrounds or studying technical fields—frequently struggle to monitor their academic performance, plan realistic weekly study schedules, identify scholarship or tuition-aid eligibility, and locate free, reliable reference textbooks. High textbook costs and poor academic planning often lead to preventable academic probation or dropouts.

### 1.2 Proposed Solution: EduNest
**EduNest** is an Android mobile application built with Flutter and SQLite designed to empower students toward academic success under **UN Sustainable Development Goal 4 (Quality Education)**. EduNest provides:
1. **Curated SDG 4 Learning Hub (Info Page):** Free study guides, scholarship criteria, and educational resources stored locally for offline access.
2. **Academic & Study Load Calculator (Input → Calculation → Display Result):** Students enter their profile and subject grades/credit hours. EduNest computes their **GPA**, **recommended weekly study hours**, and **scholarship / academic aid eligibility status**, saves the record to SQLite, and lets them **export a formatted PDF Academic Report**.
3. **Open Library Free Book Finder (External REST API):** Live integration with the Open Library REST API so students can search real, free educational textbooks by subject anytime.
4. **Secure Admin Management Portal (Admin Page):** Protected by **SHA-256 hashed credentials**, enabling administrators to view all submitted student records, update or delete records, manage/import learning resources from the API, export an all-records PDF summary, and securely log out.

### 1.3 Mobile UX/UI Best Practices Justification
* **Thumb-Friendly Bottom Navigation:** Uses a 4-destination Material 3 `NavigationBar` (`Info`, `Calculate`, `Books API`, `Admin`) at the bottom of the screen for effortless one-handed switching.
* **Card-Based Visual Hierarchy:** Groups information into clean cards (SDG 4 banner, resource cards, result summary card, admin record cards) to prevent information overload on small mobile screens.
* **Immediate Validation & Clear Feedback:** Every input form validates required fields and valid numeric ranges (e.g., credit hours > 0, valid email format) and displays clear error messages or green confirmation SnackBars.
* **Accessibility & Readability:** High-contrast typography anchored by the official UN SDG 4 red accent (`#C5192D`) on a clean light background, with adequate touch targets (minimum 48dp height for buttons).
* **Offline-First Core with Online Enhancement:** Core calculations and saved resources work offline via SQLite, while external book search gracefully handles offline/network errors with clear user prompts.

### 1.4 SDG 4 Alignment & Well-Defined Scope
* **Chosen Pillar:** **SDG 4 – Quality Education** (*"Ensure inclusive and equitable quality education and promote lifelong learning opportunities for all"*).
* **Target Alignment:**
  * **Target 4.3:** Equal access to affordable and quality technical, vocational, and tertiary education (scholarship eligibility guidance + free Open Library textbooks).
  * **Target 4.4:** Increase skills for academic and technical success (personalized weekly study-hour planning and curated cybersecurity/study resources).
* **Scope Boundaries:** Focused on single-device Android usage with local SQLite persistence (`sqflite`), public read-only Open Library API queries, local PDF generation/preview, and role-separated User vs. Admin screens.

---

## 2. System Analysis *(Report Section 2)*

### 2.1 Target Users
1. **Students (Normal Users):** University/college students who want to calculate GPA, plan weekly study hours, check scholarship/aid eligibility, export PDF academic summaries, and find free reference books.
2. **Education Administrators (Admin Users):** Lecturers, academic advisors, or system admins who monitor student submissions, correct or remove invalid records, curate free learning resources, and generate summary PDF reports.

### 2.2 Functional Requirements
* **User Module:**
  * View SDG 4 overview and curated learning resources from SQLite.
  * Input student details (name, numeric **Student ID**, education level, **semester 1–11**) and dynamic subject rows (subject name, credit hours, grade including `C-` and `D+`).
  * Look up **My Saved Semesters & CGPA** by Student ID to review past results and weighted overall CGPA.
  * Perform calculation:
    * $\text{GPA} = \frac{\sum (\text{Grade Point} \times \text{Credit Hours})}{\sum \text{Credit Hours}}$
    * $\text{Recommended Weekly Study Hours} = \text{Total Credits} \times 2$ (adjusted $+4$ hrs if GPA $< 3.00$)
    * **Eligibility Status:**
      * GPA $\ge 3.50$ → *Dean's List & Full Scholarship Eligible*
      * $3.00 \le \text{GPA} < 3.50$ → *Good Standing & Partial Aid Eligible*
      * $2.50 \le \text{GPA} < 3.00$ → *Pass — Peer Tutoring Recommended*
      * GPA $< 2.50$ → *Academic Support Needed*
  * Display formatted calculation results and save to SQLite (`Create`).
  * Export individual result as a PDF document (**Advanced Feature 1**).
  * Search free readable educational books via Open Library REST API with quick topic filters (`Cybersecurity`, `Mobile Computing`, `Artificial Intelligence`, `Mathematics`, `Python`, `Study Skills`), in-app summary dialog, and online book reader (**Advanced Feature 2**).
* **Admin Module:**
  * Authenticate using username and password verified against SHA-256 hash in SQLite.
  * View all saved student calculation records and curated learning resources (`Read`).
  * Edit/update existing student records or resources (`Update`).
  * Delete student records or resources with confirmation dialog (`Delete`).
  * Import a book directly from the Open Library API into `learning_resources` (**Advanced Feature 1**).
  * Export all student records as an Admin Summary PDF (**Advanced Feature 2**).
  * Log out securely, clearing the active admin session state.

### 2.3 Non-Functional & Security Requirements *(Cybersecurity Focus)*
* **Authentication Security:** Admin passwords are never stored in plaintext; they are hashed with **SHA-256** (`crypto` package) before database storage and comparison, protected by a **3-attempt login lockout (15-second cooldown)** against brute-force guessing.
* **SQL Injection Prevention:** All SQLite queries use parameterized placeholders (`whereArgs: [...]`) instead of raw string concatenation.
* **Input Validation:** Client-side regex & numeric validation rejects empty fields, non-numeric Student IDs, and invalid credit hour ranges, showing explicit error messages.

---

## 3. User Flow Diagrams *(Report Section 3a)*

### 3.1 User Side Flow Diagram
```mermaid
flowchart TD
    Start(["Launch EduNest App"]) --> Nav["Bottom Navigation Bar"]

    Nav --> T1["Tab 1: Info & Resources"]
    Nav --> T2["Tab 2: GPA & Study Calculator"]
    Nav --> T3["Tab 3: Free Books (API)"]
    Nav --> T4["Tab 4: Admin Portal"]

    T1 --> ViewInfo["Read SDG 4 Mission & Curated Resources (SQLite READ)"]

    T2 --> InputForm["Enter Student Info & Subject Grades/Credits"]
    InputForm --> Validate{"Valid Input?"}
    Validate -- "No" --> ErrMsg["Show Field Validation Error"] --> InputForm
    Validate -- "Yes" --> Calc["Calculate GPA, Study Hours & Eligibility"]
    Calc --> SaveDB["Save to SQLite: students & academic_records (CREATE)"]
    SaveDB --> ResultScreen["Display Result Screen"]
    ResultScreen --> ExportUserPDF["Tap 'Export PDF Report' (Advanced Feature)"]
    ResultScreen --> Recalc["Tap 'New Calculation'"] --> InputForm

    T3 --> SearchInput["Enter Subject / Keyword"]
    SearchInput --> CallAPI["HTTP GET Open Library REST API (Advanced Feature)"]
    CallAPI --> APICheck{"Response OK?"}
    APICheck -- "No / Offline" --> APIErr["Display Network / Empty Error Message"]
    APICheck -- "Yes" --> BookList["Display Book List (Cover, Title, Author, Year)"]
```

### 3.2 Admin Side Flow Diagram
```mermaid
flowchart TD
    AdminTab["Tap Tab 4: Admin"] --> LoginScreen["Admin Login Screen"]
    LoginScreen --> EnterCreds["Enter Username & Password"]
    EnterCreds --> HashCheck{"SHA-256 Match in admins Table?"}
    HashCheck -- "No" --> LoginErr["Show 'Invalid Username or Password' Error"] --> LoginScreen
    HashCheck -- "Yes" --> Dashboard["Admin Dashboard"]

    Dashboard --> SubTab1["Student Records Tab"]
    Dashboard --> SubTab2["Learning Resources Tab"]
    Dashboard --> ExportAll["Tap 'Export Summary PDF' (Advanced Feature)"]
    Dashboard --> LogoutBtn["Tap 'Logout' Button"]

    SubTab1 --> ViewRecords["View All Student Records (SQLite READ)"]
    ViewRecords --> EditRec["Tap Edit -> Update Dialog (SQLite UPDATE)"]
    ViewRecords --> DelRec["Tap Delete -> Confirm Dialog (SQLite DELETE)"]

    SubTab2 --> ViewRes["View Curated Resources (SQLite READ)"]
    ViewRes --> AddManual["Add / Edit / Delete Resource (SQLite CRUD)"]
    ViewRes --> ImportAPI["Search & Import Book via Open Library API (Advanced Feature)"]

    LogoutBtn --> ClearSession["Clear Admin Session"] --> LoginScreen
```

---

## 4. Annotated Low-Fidelity Wireframes — 6 Screens *(Report Section 3b)*

> **Visual Mockups Included:** Open [EduNest_Wireframes.html](file:///d:/MOBILE%20AND%20UBIQUITOUS%20COMPUTING/Project/docs/EduNest_Wireframes.html) in Chrome or Edge to view and screenshot all 6 visual low-fidelity wireframes with numbered annotation pins for your PDF report.

---

### Screen 1: SDG 4 Info & Learning Resources *(User — Info Page)*
* **Header:** AppBar with app title **"EduNest"** and Refresh icon button.
* **Body:**
  * **Section A — SDG 4 Mission Banner Card:** Displays SDG 4 icon, *"SDG 4: Quality Education"*, and student-friendly EduNest mission summary.
  * **Section B — Quick Action Card:** Shortcut button *"Start GPA & Study Calculation"* that jumps directly to Tab 2.
  * **Section C — Curated Free Resources List:** Scrollable card list fetched from SQLite `learning_resources` showing resource title, category chip, author, and description.
* **Navigation:** Bottom `NavigationBar` with 4 icons: **Info** *(active)*, **Calculate**, **Books API**, **Admin**.
* **Annotations:**
  1. **AppBar Title:** Establishes brand identity (`EduNest`) and active SDG theme.
  2. **SDG 4 Info Card:** Educates users on SDG 4 objectives and justifies app purpose.
  3. **Quick-Start CTA Button:** Reduces friction by guiding new users straight into the calculator workflow.
  4. **Resource Cards (SQLite READ):** Dynamically loads admin-curated study materials so users can learn offline.
  5. **Bottom Navigation Bar:** Persistent global navigation across all primary app modules.

---

### Screen 2: GPA & Study Input Form *(User — Input Data & Calculation Trigger)*
* **Header:** AppBar titled **"GPA & Study Calculator"** with a Reset icon button.
* **Body:**
  * **Section A — Student Profile Card:** Input fields for **Student Name**, **Student ID (numeric, e.g., `52213124001`)**, **Education Level Dropdown** *(Foundation, Diploma, Degree, Postgraduate)*, and **Semester Dropdown** *(Semester 1 – Semester 11)*, plus a **"View My Saved Semesters & CGPA"** lookup button.
  * **Section B — Subject & Grade Rows:** Dynamic list of subject cards where each row contains **Subject Name**, **Credit Hours (1–6)**, **Grade Dropdown** *(A, A-, B+, B, B-, C+, C, D, F)*, and a remove icon; plus an **"+ Add Subject"** button.
  * **Section C — Validation Alert Area:** Inline red validation text below invalid/empty fields.
* **Action / Footer:** Full-width primary button **"Calculate & Save Result"** above the persistent Bottom Navigation Bar.
* **Annotations:**
  1. **Reset Action Icon:** Clears form fields quickly for a fresh entry.
  2. **Student Details Form:** Captures user profile saved to the `students` table.
  3. **Education Level Dropdown:** Standardizes input values and prevents typos.
  4. **Dynamic Subject List + Add Button:** Lets students enter any number of courses cleanly.
  5. **Calculate & Save Primary Button:** Triggers input validation, runs GPA/study-hour/eligibility formulas, writes to SQLite (`CREATE`), and navigates to Screen 3.

---

### Screen 3: Calculation Result & PDF Export *(User — Display Result + Advanced Feature)*
* **Header:** AppBar titled **"Academic Result"** with a Back arrow to return to the calculator.
* **Body:**
  * **Section A — GPA Score Summary Card:** Prominent circular/highlighted display of **Calculated GPA (e.g., 3.65 / 4.00)** and color-coded **Eligibility Status Badge** *(e.g., Dean's List & Full Scholarship Eligible)*.
  * **Section B — Breakdown Metrics Row:** Two side-by-side stat cards showing **Total Credits** and **Recommended Study Hours / Week**.
  * **Section C — Personalized Recommendation Card:** Actionable study advice and scholarship guidance tailored to the calculated GPA tier.
* **Action / Footer:** Two buttons: **"Export Report as PDF"** *(Primary — Advanced Feature)* and **"New Calculation"** *(Secondary outline button)*.
* **Annotations:**
  1. **Back Navigation Arrow:** Allows user to return to Screen 2 cleanly.
  2. **GPA & Eligibility Highlight Card:** Immediately communicates the key calculation result using clear typography and status color.
  3. **Study Hours & Credits Cards:** Breaks down workload metrics at a glance.
  4. **Personalized Guidance Box:** Connects the calculation output to practical SDG 4 academic improvement steps.
  5. **Export PDF Button (Advanced Feature):** Invokes `PdfService.exportStudentResultPdf()` to preview, save, or print a formal academic report.

---

### Screen 4: Free Books Search *(User — Open Library REST API Advanced Feature)*
* **Header:** AppBar titled **"Free Books (Open Library API)"**.
* **Body:**
  * **Section A — Search Bar, Quick Topic Chips & Filter:** Text input (*"Search subject..."*) with Search button + quick-tap chips (`Cybersecurity`, `Mobile Computing`, `Artificial Intelligence`, `Mathematics`, `Python`, `Study Skills`) + **"Show readable online eBooks only"** checkbox.
  * **Section B — Status / Error Feedback Area:** Loading spinner while fetching, or clear error box if offline / no results found (10-second timeout).
  * **Section C — Book Results List:** Scrollable cards showing **Book Cover Thumbnail**, **Title**, **Author**, **First Publish Year**, **Access Status Badge** (`Free to Read` / `Borrow / Preview`), **Details** button (fetches live summary dialog), and **Read** button (opens online book reader via `url_launcher`).
* **Navigation:** Persistent Bottom `NavigationBar` (**Books API** active).
* **Annotations:**
  1. **Search Input & Trigger Button:** Accepts user query and calls `BookApiService.searchBooks()`.
  2. **Quick Topic Chips:** One-tap search presets for faster mobile discovery.
  3. **Loading / Error State Banner:** Demonstrates robust error handling (e.g., empty search or network error) for UX clarity and report screenshots.
  4. **API Result Cards:** Renders live JSON data (cover image + metadata) supporting SDG 4 free educational access.

---

### Screen 5: Admin Login *(Admin — Authentication)*
* **Header:** AppBar titled **"Admin Login"**.
* **Body:**
  * **Centered Login Card:** Lock/shield icon, title **"Administrator Access"**, **Username TextField**, **Password TextField** (with show/hide visibility toggle), inline error message box *(e.g., "Invalid username or password")*, and **"Login"** primary button.
  * **Security Note Footer:** Small caption noting *"Protected with SHA-256 password verification."*
* **Navigation:** Persistent Bottom `NavigationBar` (**Admin** active).
* **Annotations:**
  1. **Admin Shield Header:** Visually separates privileged admin area from normal student screens.
  2. **Username & Masked Password Inputs:** Standard credential inputs with obscure-text toggle for mobile usability.
  3. **Inline Error Feedback:** Displays clear error alert on failed login attempts without revealing which field failed.
  4. **Login Button:** Hashes password with SHA-256 and queries SQLite `admins` table via parameterized query before unlocking Screen 6.

---

### Screen 6: Admin Dashboard *(Admin — View All, Update, Delete, API Import, PDF Export, Logout)*
* **Header:** AppBar titled **"Admin Dashboard"** with two action icons: **Export Summary PDF** *(PDF icon — Advanced Feature)* and **Logout** *(Exit icon)*.
* **Body:**
  * **Section A — Top Summary Stats Strip:** Quick counters showing **Total Student Records** and **Total Learning Resources**.
  * **Section B — Segmented Tab Switcher:** Switches between **"Student Records"** and **"Learning Resources"**.
  * **Section C — Manageable Data List (CRUD):**
    * *In Student Records tab:* Cards displaying Student Name, GPA, Study Hours, Eligibility Status, Date, plus **Edit** *(Update)* and **Delete** *(Delete with confirmation dialog)* icon buttons.
    * *In Learning Resources tab:* Cards displaying curated resources with **Edit** / **Delete** buttons, plus a Floating Action Button (FAB) to **Add Resource Manually** or **Import from Open Library API** *(Advanced Feature)*.
* **Navigation:** Persistent Bottom `NavigationBar` (**Admin** active).
* **Annotations:**
  1. **Export Summary PDF Icon (Advanced Feature):** Generates a multi-row table PDF of all student records via `PdfService.exportAdminSummaryPdf()`.
  2. **Logout Icon Button:** Ends the authenticated admin session and returns to Screen 5.
  3. **Dashboard Metric Cards:** Gives admin an instant overview of stored database records.
  4. **Tab Switcher (Records / Resources):** Organizes CRUD management across related database tables cleanly.
  5. **Edit & Delete Row Actions:** Opens an Edit Modal (`UPDATE`) or Delete Confirmation Dialog (`DELETE`) directly connected to SQLite.
  6. **Add / API Import FAB (Advanced Feature):** Lets admin add new resources or fetch real books from the Open Library API straight into `learning_resources` (`CREATE`).

---

## 5. Database Design *(Report Section 5)*

### 5.1 Entity-Relationship Diagram (4 Related Tables)
```mermaid
erDiagram
    ADMINS ||--o{ LEARNING_RESOURCES : "manages (1:N)"
    STUDENTS ||--o{ ACADEMIC_RECORDS : "submits (1:N)"

    ADMINS {
        INTEGER admin_id PK
        TEXT username UK
        TEXT password_hash
        TEXT full_name
    }

    LEARNING_RESOURCES {
        INTEGER resource_id PK
        INTEGER admin_id FK
        TEXT title
        TEXT author
        TEXT category
        TEXT description
        TEXT created_at
    }

    STUDENTS {
        INTEGER student_id PK
        TEXT name
        TEXT student_code
        TEXT education_level
        TEXT created_at
    }

    ACADEMIC_RECORDS {
        INTEGER record_id PK
        INTEGER student_id FK
        TEXT semester
        INTEGER total_subjects
        INTEGER total_credits
        REAL calculated_gpa
        INTEGER recommended_hours
        TEXT eligibility_status
        TEXT created_at
    }
```

### 5.2 Table Structures
1. **`admins`** — Stores administrator login accounts with SHA-256 hashed passwords.
   * `admin_id` (`INTEGER`, Primary Key, Autoincrement)
   * `username` (`TEXT`, Not Null, Unique)
   * `password_hash` (`TEXT`, Not Null)
   * `full_name` (`TEXT`, Not Null)
2. **`students`** — Stores student profile details entered on the Calculator screen.
   * `student_id` (`INTEGER`, Primary Key, Autoincrement)
   * `name` (`TEXT`, Not Null)
   * `student_code` (`TEXT`, Not Null — numeric Student ID, e.g. `52213124001`)
   * `education_level` (`TEXT`, Not Null)
   * `created_at` (`TEXT`, Not Null)
3. **`academic_records`** — Stores each GPA & study-hour calculation linked to a student.
   * `record_id` (`INTEGER`, Primary Key, Autoincrement)
   * `student_id` (`INTEGER`, Not Null, **Foreign Key → `students.student_id`** `ON DELETE CASCADE`)
   * `semester` (`TEXT`, Not Null, Default `'Semester 1'` — supports `Semester 1` to `Semester 11`)
   * `total_subjects` (`INTEGER`, Not Null)
   * `total_credits` (`INTEGER`, Not Null)
   * `calculated_gpa` (`REAL`, Not Null)
   * `recommended_hours` (`INTEGER`, Not Null)
   * `eligibility_status` (`TEXT`, Not Null)
   * `created_at` (`TEXT`, Not Null)
4. **`learning_resources`** — Stores SDG 4 study guides & API-imported books managed by an admin.
   * `resource_id` (`INTEGER`, Primary Key, Autoincrement)
   * `admin_id` (`INTEGER`, Not Null, **Foreign Key → `admins.admin_id`** `ON DELETE CASCADE`)
   * `title` (`TEXT`, Not Null)
   * `author` (`TEXT`, Not Null)
   * `category` (`TEXT`, Not Null)
   * `description` (`TEXT`, Not Null)
   * `created_at` (`TEXT`, Not Null)

### 5.3 Full CRUD Operations Mapping
| Operation | SQLite Method (`database_helper.dart`) | Where Used in App |
| :--- | :--- | :--- |
| **Create (C)** | `insertStudent()`, `insertAcademicRecord()`, `insertLearningResource()` | User submits GPA calculation; Admin adds or imports a learning resource. |
| **Read (R)** | `loginAdmin()`, `getAllAcademicRecords()`, `getAllLearningResources()` | User views Info resources; Admin logs in and views all student records & resources. |
| **Update (U)** | `updateAcademicRecord()`, `updateLearningResource()` | Admin edits a student's GPA/eligibility/study hours or updates a learning resource. |
| **Delete (D)** | `deleteAcademicRecord()`, `deleteLearningResource()` | Admin deletes a student record or removes a learning resource. |
