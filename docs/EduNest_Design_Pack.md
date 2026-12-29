# EduNest — System Design & UI/UX Blueprint (SDG 4: Quality Education)

**Course:** ISB26603 – Mobile and Ubiquitous Computing (UniKL MIIT)  
**Theme:** Empowering Sustainable Futures — **SDG 4: Quality Education**  
**App Name:** EduNest  
**Platform & Tech Stack:** Flutter / Dart (Android) + SQLite (`sqflite`) + Open Library REST API (`http`) + PDF Export (`pdf` / `printing`) + SHA-256 Hashing (`crypto`) + Saved Settings (`shared_preferences`)  

---

## 0. Rubric Alignment Checklist (Target: Excellent 5/5 on Every Criterion)

| Rubric Criteria | Weight | How **EduNest** Meets "Excellent (5)" / Current Status |
| :--- | :---: | :--- |
| **Concept Summary** | ×2 (10) | Full introduction, real student background/problem, EduNest solution, and clear mobile UX/UI design justifications (Section 1). |
| **SDG Alignment** | ×1 (5) | Directly addresses **SDG 4 (Quality Education — Targets 4.3 and 4.4)** with well-defined scope: GPA/study planning, scholarship eligibility guidance, and free open educational books. |
| **Structure & Layout** | ×1 (5) | Consistent 3-tab bottom navigation (Info, Books, Calculate), a separate full-screen admin area and Settings page, clear visual hierarchy, card-based sections, and clean form validation. Every colour comes from one file, so all 7 screens look consistent in light and dark mode. |
| **UI Components** | ×2 (10) | Complete set of mobile UI components: AppBar headers, cards, text fields, dropdowns, dynamic subject rows, primary/secondary buttons, dialogs, SnackBars, search bar, checkbox, radio buttons, expandable subject list, bottom navigation bar, and a clickable EduNest logo that opens a vertical top navigation bar. Student headers share one reusable emerald gradient bar. |
| **Creativity** | ×1 (5) | Combines academic self-assessment (GPA + study hours + scholarship eligibility) with live Open Library book discovery, instant PDF study reports, and cybersecurity-aware SHA-256 admin authentication. Students can also personalise the app with dark mode, larger text, a choice of background patterns drawn in code, and saved details that fill in the calculator. |
| **Clarity of Wireframe (Annotation)** | ×2 (10) | 7 distinct annotated low-fidelity screens (exceeding the minimum of 4) with numbered callouts explaining each element's purpose and user flow role (Section 4 + `EduNest_Wireframes.html`). |
| **User Page** | ×2 (10) | All 4 core elements (**Info**, **Input**, **Calculation**, **Display Result**) + **2 Advanced Features** (**Open Library REST API** book search + **PDF Result Export**). |
| **Admin Page** | ×2 (10) | All 4 core elements (**Login**, **View All Data**, **Update & Delete**, **Logout**) + **2 Advanced Features** (**Import API Books to SQLite** + **Export All Records Summary PDF**), secured with SHA-256 password hashing and a login lockout. |
| **Database** | ×2 (10) | **4 related SQLite tables** (`admins`, `students`, `academic_records`, `learning_resources`) with PK/FK constraints and full **CRUD** (Create, Read, Update, Delete). |
| **Prototype Quality** | (5) | **Built, final check pending.** All screens work on an Android emulator and automated tests cover navigation, saving, the reset confirmation, Settings, dark mode colours, admin edits and the database upgrade. Still to do: a full run on a real phone. |
| **Presentation Skills** | (5) | **Not done yet.** Slides and rehearsal are still to be prepared by the group. |
| **Video** | (10) | **Not recorded yet.** A 3-minute script is ready in `Submission_Checklist.md`. |
| **Submission** | (5) | **Not submitted yet.** The remaining items are listed in `Submission_Checklist.md`. |

---

## 1. Concept Summary & SDG 4 Alignment *(Report Section 1: Introduction)*

### 1.1 Introduction & Background
University and college students—especially those from lower-income backgrounds or studying technical fields—frequently struggle to monitor their academic performance, plan realistic weekly study schedules, identify scholarship or tuition-aid eligibility, and locate free, reliable reference textbooks. High textbook costs and poor academic planning often lead to preventable academic probation or dropouts.

### 1.2 Proposed Solution: EduNest
**EduNest** is an Android mobile application built with Flutter and SQLite designed to empower students toward academic success under **UN Sustainable Development Goal 4 (Quality Education)**. EduNest provides:
1. **Curated SDG 4 Learning Hub (Info Page):** Free study guides, scholarship criteria, and educational resources stored locally for offline access.
2. **Academic & Study Load Calculator (Input → Calculation → Display Result):** Students enter their profile and subject grades/credit hours. EduNest computes their **GPA**, **recommended weekly study hours**, and **scholarship / academic aid eligibility status**, saves the record to SQLite, and lets them **export a formatted PDF Academic Report**.
3. **Open Library Free Book Finder (External REST API):** Live integration with the Open Library REST API so students can search real, free educational textbooks by subject anytime.
4. **Secure Admin Management Portal (Admin Page):** Protected by **SHA-256 hashed credentials**, enabling administrators to view all submitted student records, update or delete records, manage/import learning resources from the API, export a PDF summary of all or searched records, and securely log out.

### 1.3 Mobile UX/UI Best Practices Justification
* **Thumb-Friendly Bottom Navigation:** Uses a 3-tab `BottomNavigationBar` (`Info`, `Books`, `Calculate`) for easy one-handed switching. Each tab keeps its state, so a half-filled calculator form is not lost when the student checks Books.
* **Separate Admin Area:** Admin pages open full screen from the logo on the Info page. Students are not shown an Admin tab they do not need, and a green "Back to main page" bar always leads back.
* **Card-Based Visual Hierarchy:** Groups information into clean cards (SDG 4 banner, resource cards, result summary card, admin record cards) to prevent information overload on small mobile screens.
* **Immediate Validation & Clear Feedback:** Every input form validates required fields and valid numeric ranges (e.g., credit hours from 1 to 6, Student ID of 6-12 digits) and displays clear error messages or green confirmation SnackBars.
* **Accessibility & Readability:** Student screens use emerald (`#18725F`) and admin screens use navy (`#2C4A6E`), so users always know which area they are in. Red is used only for errors, delete and reset. The main text and background colours have a contrast of at least 4.5:1 in both light and dark mode, and an automated test checks this. The logo button and top navigation items have touch areas of at least 48dp.
* **Emerald Gradient Headers:** The student bars and the SDG 4 card fade softly from `#007B64` in the middle to `#00624E` at the sides. The calm green suits a study app, the gradient makes the header easy to tell apart from the page, and white text on it stays readable (at least 5.2:1). Buttons, tabs and inputs keep flat colours so their text stays clear.
* **Dark Mode:** Students often study at night. A dark page is less bright in a dark room, and each student can choose Light, Dark or the phone's own setting.
* **Text Size:** The app follows the phone's text size, and Large adds about 15% for students who find small text hard to read.
* **Background Patterns:** A faint line pattern makes the student pages feel more personal and engaging, and each student can pick one or turn it off. The lines use only 14% opacity and cards stay solid, so text stays readable. Admin pages stay plain because they show a lot of data.
* **Reset Confirmation:** Reset removes everything the student typed, and the button is easy to tap by accident. The app asks first, and only the final Reset button is red.
* **Less Typing:** Optional saved details fill in the name, Student ID and education level, because typing on a phone is slow. They never replace text the student has already typed.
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
  * Ask before resetting the calculator form. Cancel, tapping outside and the Android back button keep the form. An untouched form shows a message instead.
  * Open **Settings** from the top navigation bar without logging in:
    * **Appearance:** Light (default), Dark or Use phone setting.
    * **Text size:** Normal or Large.
    * **Background:** None, Geometry (default), Circles and Stripes or Circuit, shown behind the student pages.
    * **My details:** save or clear an optional name, Student ID and education level, which fill in an untouched calculator form.
    * **About EduNest:** app version, purpose and source of the book data.
  * Keep the Settings choices after the app is closed and reopened.
  * Ask before replacing a semester that is already saved. CGPA counts only the newest record of each semester.
  * Display formatted calculation results and save to SQLite (`Create`).
  * Export individual result as a PDF document (**Advanced Feature 1**).
  * Search free readable educational books via Open Library REST API with quick topic filters (`Cybersecurity`, `Mobile Computing`, `Artificial Intelligence`, `Mathematics`, `Python`, `Study Skills`), in-app summary dialog, and online book reader (**Advanced Feature 2**).
* **Admin Module:**
  * Authenticate using username and password verified against SHA-256 hash in SQLite.
  * View all saved student calculation records, including every subject, credit hour and grade, and curated learning resources (`Read`).
  * Edit/update student details, semester, GPA, study hours or resources (`Update`). The eligibility status is set from the GPA automatically.
  * Delete student records or resources with confirmation dialog (`Delete`). Deleting a student's last record also removes the student.
  * Add an optional `http`/`https` link to a resource.
  * Import a book directly from the Open Library API into `learning_resources` (**Advanced Feature 1**).
  * Export all or searched student records as an Admin Summary PDF (**Advanced Feature 2**).
  * Return to the Info page while staying logged in, or log out to clear the admin session. The session is kept in memory only, so closing the app also logs the admin out.

### 2.3 Non-Functional & Security Requirements *(Cybersecurity Focus)*
* **Authentication Security:** Admin passwords are never stored in plaintext; they are hashed with **SHA-256** (`crypto` package) before database storage and comparison, protected by a **3-attempt login lockout (15-second cooldown)** against brute-force guessing. Leaving and reopening the login page does not remove the lock.
* **SQL Injection Prevention:** All SQLite queries use parameterized placeholders (`whereArgs: [...]`) instead of joining user input into the SQL text.
* **Input Validation:** Client-side regex & numeric validation rejects empty fields, non-numeric Student IDs, and invalid credit hour ranges, showing explicit error messages.
* **Settings Storage:** Settings and My details are kept in the app's own storage with `shared_preferences`. The admin password and login session are never stored there.
* **Usability:** Changing the theme, text size or background applies at once and does not clear a half-filled calculator form, change the tab or log the admin out.

---

## 3. User Flow Diagrams *(Report Section 3a)*

### 3.1 User Side Flow Diagram
```mermaid
flowchart TD
    Start(["Launch EduNest App"]) --> T1["Tab 1: Info & Resources"]
    T1 --> Nav["Bottom Navigation Bar"]
    Nav --> T1
    Nav --> T2["Tab 2: Free Books (API)"]
    Nav --> T3["Tab 3: GPA & Study Calculator"]

    T1 --> ViewInfo["Read SDG 4 Mission & Curated Resources (SQLite READ)"]
    T1 --> StartBtn["Tap 'Start GPA & Study Calculator'"] --> T3
    T1 --> Logo["Tap EduNest Logo"] --> TopBar["Top Navigation Bar Opens"]
    TopBar -- "Admin Login / Dashboard" --> AdminArea["Admin Area (see 3.2)"]
    TopBar -- "Settings" --> Settings["Settings Screen"]
    Settings --> Look["Choose Light / Dark / Phone Setting, Text Size & Background"] --> Saved["Saved on the Phone, Applied at Once"]
    Settings --> Details["Save or Clear My Details"] --> Saved

    T2 --> SearchInput["Enter Subject / Keyword"]
    SearchInput --> CallAPI["HTTP GET Open Library REST API (Advanced Feature)"]
    CallAPI --> APICheck{"Response OK?"}
    APICheck -- "No / Offline" --> APIErr["Display Network / Empty Error Message"]
    APICheck -- "Yes" --> BookList["Display Book List (Cover, Title, Author, Year)"]

    T3 --> InputForm["Enter Student Info & Subject Grades/Credits (Starts With My Details If Saved)"]
    InputForm --> ResetBtn["Tap 'Reset'"] --> Touched{"Anything Typed or Changed?"}
    Touched -- "No" --> EmptyMsg["Show 'The form is already empty.'"] --> InputForm
    Touched -- "Yes" --> AskReset{"Reset Form?"}
    AskReset -- "Cancel" --> InputForm
    AskReset -- "Reset" --> Fresh["Clear Form, Fill In My Details"] --> InputForm
    InputForm --> Validate{"Valid Input?"}
    Validate -- "No" --> ErrMsg["Show Field Validation Error"] --> InputForm
    Validate -- "Yes" --> Exists{"Semester Already Saved?"}
    Exists -- "No" --> Calc["Calculate GPA, Study Hours & Eligibility"]
    Exists -- "Yes" --> Ask{"Replace It?"}
    Ask -- "Cancel" --> InputForm
    Ask -- "Replace" --> Calc
    Calc --> SaveDB["Save to SQLite: students & academic_records (CREATE / UPDATE)"]
    SaveDB --> ResultScreen["Display Result Screen"]
    ResultScreen --> ExportUserPDF["Tap 'Export Report as PDF' (Advanced Feature)"]
    ResultScreen --> Recalc["Tap 'Back to Calculator'"] --> InputForm
```

### 3.2 Admin Side Flow Diagram
```mermaid
flowchart TD
    Info["Info Page: Tap EduNest Logo"] --> Session{"Admin Logged In?"}
    Session -- "No" --> BarOut["Top Bar: Admin Login"] --> LoginScreen["Admin Login Screen"]
    Session -- "Yes" --> BarIn["Top Bar: Admin Dashboard / Logout"]
    BarIn -- "Admin Dashboard" --> Dashboard["Admin Dashboard"]
    BarIn -- "Logout" --> StayInfo["Clear Session, Stay on Info"]

    LoginScreen --> EnterCreds["Enter Username & Password"]
    EnterCreds --> HashCheck{"SHA-256 Match in admins Table?"}
    HashCheck -- "No" --> LoginErr["Show Error (3 Failures = 15-Second Lock)"] --> LoginScreen
    HashCheck -- "Yes" --> Dashboard

    Dashboard --> SubTab1["Student Records Tab"]
    Dashboard --> SubTab2["Resources Tab"]
    Dashboard --> ExportAll["Tap 'Export Summary PDF' (Advanced Feature)"]
    Dashboard --> LogoutBtn["Tap 'Logout' Button"]

    SubTab1 --> ViewRecords["View All Student Records & Subjects (SQLite READ)"]
    ViewRecords --> EditRec["Tap Edit -> Update Dialog (SQLite UPDATE)"]
    ViewRecords --> DelRec["Tap Delete -> Confirm Dialog (SQLite DELETE)"]

    SubTab2 --> ViewRes["View Curated Resources (SQLite READ)"]
    ViewRes --> AddManual["Add / Edit / Delete Resource (SQLite CRUD)"]
    ViewRes --> ImportAPI["Search & Import Book via Open Library API (Advanced Feature)"]

    LogoutBtn --> ClearSession["Clear Admin Session"] --> LoginScreen
    LoginScreen -- "EduNest bar or Android back" --> BackInfo["Back to Info Page"]
    Dashboard -- "EduNest bar or Android back (still logged in)" --> BackInfo
```

---

## 4. Annotated Low-Fidelity Wireframes — 7 Screens *(Report Section 3b)*

> **Visual Mockups Included:** Open [EduNest_Wireframes.html](EduNest_Wireframes.html) in Chrome or Edge to view and screenshot all 7 visual low-fidelity wireframes with numbered annotation pins for your PDF report.

---

### Screen 1: SDG 4 Info & Learning Resources *(User — Info Page)*
* **Header:** Emerald gradient AppBar with the clickable **EduNest logo**, app title **"EduNest"** and Refresh icon button. Tapping the logo opens a **top navigation bar** under the AppBar.
* **Body:**
  * **Section A — SDG 4 Mission Banner Card:** Displays SDG 4 icon, *"SDG 4: Quality Education"*, and student-friendly EduNest mission summary in white on the emerald gradient.
  * **Section B — Quick Action Card:** Shortcut button *"Start GPA & Study Calculator"* that opens the Calculate tab (Tab 3).
  * **Section C — Curated Free Resources List:** Scrollable card list fetched from SQLite `learning_resources` showing resource title, category chip, author, and description, plus a **"Read / Open Link"** button when the resource has a link.
* **Navigation:** Bottom `BottomNavigationBar` with 3 tabs: **Info** *(active)*, **Books**, **Calculate**. The top navigation bar is a vertical list: **Admin Login** when logged out, or **Admin Dashboard** and **Logout** when logged in. **Settings** is always last.
* **Annotations:**
  1. **Clickable Logo (Info page only):** Opens and closes the top navigation bar. A small arrow shows that it can be tapped.
  2. **Top Navigation Bar:** Leads to the admin area. It is closed by default and closes after an item is tapped or the tab changes.
  3. **Settings Item:** Always the last item. Opens Screen 7 for everyone, without a login.
  4. **SDG 4 Info Card:** Educates users on SDG 4 objectives and justifies app purpose.
  5. **Quick-Start Button:** Guides new users straight to the calculator.
  6. **Resource Cards (SQLite READ):** Loads admin-curated study materials so users can learn offline.
  7. **Bottom Navigation Bar:** Switches between the three student tabs.

---

### Screen 2: GPA & Study Input Form *(User — Input Data & Calculation Trigger)*
* **Header:** AppBar titled **"GPA & Study Calculator"** with a Reset button.
* **Body:**
  * **Section A — Student Profile Card:** Input fields for **Student Name**, **Student ID (numeric, e.g., `52213124001`)**, **Education Level Dropdown** *(Foundation, Diploma, Degree, Postgraduate)*, and **Semester Dropdown** *(Semester 1 – Semester 11)*, plus a **"View My Saved Semesters & CGPA"** lookup button.
  * **Section B — Subject & Grade Rows:** Dynamic list of subject cards where each row contains **Subject Name**, **Credit Hours (1–6)**, **Grade Dropdown** *(A, A-, B+, B, B-, C+, C, C-, D+, D, F)*, and a remove icon; plus an **"Add Another Subject"** button.
  * **Section C — Validation Alert Area:** Inline red validation text below invalid/empty fields.
* **Action / Footer:** Full-width primary button **"Calculate & Save Result"** at the end of the form. The Bottom Navigation Bar (**Calculate** active) stays visible.
* **Annotations:**
  1. **Reset Button:** Starts a fresh form after asking first (see 6).
  2. **Student Details Form:** Captures user profile saved to the `students` table.
  3. **Education Level Dropdown:** Standardizes input values and prevents typos.
  4. **Dynamic Subject List + Add Button:** Lets students enter any number of courses cleanly.
  5. **Calculate & Save Primary Button:** Triggers input validation, runs GPA/study-hour/eligibility formulas, asks before replacing a saved semester, writes to SQLite (`CREATE` or `UPDATE`), and opens Screen 3.
  6. **Reset Confirmation Dialog:** *"Reset Form?"* with **Cancel** and a red **Reset** button. It protects the student's typing. Saved semesters are not affected.

---

### Screen 3: Calculation Result & PDF Export *(User — Display Result + Advanced Feature)*
* **Header:** AppBar titled **"Academic Result"** with a Back arrow to return to the calculator.
* **Body:**
  * **Section A — GPA Score Summary Card:** Prominent highlighted display of **Calculated GPA (e.g., 3.65 / 4.00)** and color-coded **Eligibility Status Badge** *(e.g., Dean's List & Full Scholarship Eligible)*.
  * **Section B — Breakdown Metrics Row:** Two side-by-side stat cards showing **Total Credits** and **Recommended Study Hours / Week**.
  * **Section C — Personalized Recommendation Card:** Actionable study advice and scholarship guidance tailored to the calculated GPA tier.
* **Action / Footer:** Two buttons: **"Export Report as PDF"** *(Primary — Advanced Feature)* and **"Back to Calculator"** *(Secondary outline button)*.
* **Navigation:** No bottom navigation. The page opens full screen on top of the Calculate tab.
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
* **Navigation:** Bottom `BottomNavigationBar` (**Books** active, second tab). Books load only when this tab is first opened.
* **Annotations:**
  1. **Search Input & Trigger Button:** Accepts user query and calls `BookApiService.searchBooks()`.
  2. **Quick Topic Chips:** One-tap search presets for faster mobile discovery.
  3. **Loading / Error State Banner:** Demonstrates robust error handling (e.g., empty search or network error) for UX clarity and report screenshots.
  4. **API Result Cards:** Renders live JSON data (cover image + metadata) supporting SDG 4 free educational access.

---

### Screen 5: Admin Login *(Admin — Authentication)*
* **Header:** Emerald gradient **EduNest bar** (back arrow, logo, *"Back to main page"*) above a navy AppBar titled **"Admin Portal"**.
* **Body:**
  * **Centered Login Card:** Lock/shield icon, title **"Administrator Login"**, **Username TextField**, **Password TextField** (with show/hide visibility toggle), inline error message box *(e.g., "Invalid username or password")*, and **"Login"** primary button.
  * **Security Note Footer:** Small caption noting *"Protected with SHA-256 hashing & login attempt limit"*.
* **Navigation:** No bottom navigation. The EduNest bar and the Android back button return to Screen 1.
* **Annotations:**
  1. **EduNest Bar:** Tapping anywhere on it returns to the Info page.
  2. **Navy Admin Header:** Visually separates the admin area from student screens.
  3. **Username & Masked Password Inputs:** Standard credential inputs with a show/hide toggle.
  4. **Inline Error Feedback:** Shows failed logins without revealing which field was wrong, and the 15-second lock after 3 failed attempts.
  5. **Login Button:** Hashes password with SHA-256 and queries SQLite `admins` table via parameterized query before opening Screen 6.

---

### Screen 6: Admin Dashboard *(Admin — View All, Update, Delete, API Import, PDF Export, Logout)*
* **Header:** Emerald gradient **EduNest bar** above a navy AppBar titled **"Admin Dashboard"** with two action icons: **Export Summary PDF** *(PDF icon — Advanced Feature)* and **Logout** *(Exit icon)*.
* **Body:**
  * **Section A — Top Summary Stats Strip:** Quick counters showing **Total Student Records** and **Total Learning Resources**.
  * **Section B — Segmented Tab Switcher:** Switches between **"Student Records"** and **"Resources"**.
  * **Section C — Manageable Data List (CRUD):**
    * *In Student Records tab:* Cards displaying Student Name, GPA, Study Hours, Eligibility Status, Date, an expandable **View subjects** section, plus **Edit** *(Update)* and **Delete** *(Delete with confirmation dialog)* buttons.
    * *In Resources tab:* Cards displaying curated resources with **Edit** / **Delete** buttons, plus two buttons at the bottom: **Add Manual** and **Import API Book** *(Advanced Feature)*.
* **Navigation:** No bottom navigation. The EduNest bar and the Android back button return to Screen 1.
* **Annotations:**
  1. **EduNest Bar:** Returns to the Info page. The admin stays logged in.
  2. **Export Summary PDF Icon (Advanced Feature):** Creates a table PDF of all student records, or only the searched ones, via `PdfService.exportAdminSummaryPdf()`.
  3. **Logout Icon Button:** Ends the admin session and shows Screen 5.
  4. **Dashboard Metric Cards:** Gives admin an instant overview of stored database records.
  5. **Tab Switcher (Student Records / Resources):** Organizes CRUD management across related database tables.
  6. **Edit & Delete Buttons:** Opens an edit dialog (`UPDATE`) or delete confirmation (`DELETE`) connected to SQLite.
  7. **View Subjects:** Expands to show each subject, credit hour and grade.
  8. **Add Manual / Import API Book (Advanced Feature):** Adds a resource by hand, or imports a real book from the Open Library API into `learning_resources` (`CREATE`).

---

### Screen 7: Settings *(User — Appearance, Text Size, Background, My Details, About)*
* **Header:** Emerald gradient AppBar titled **"Settings"** with a Back arrow.
* **Body:**
  * **Section A — Appearance:** Radio buttons for **Light** *(default)*, **Dark** and **Use phone setting**.
  * **Section B — Text size:** Radio buttons for **Normal** *(default)* and **Large**.
  * **Section C — Background:** Radio buttons for **None**, **Geometry** *(default)*, **Circles and Stripes** and **Circuit**, each with a small preview box.
  * **Section D — My details:** Optional **Full Name**, **Student ID** and **Education Level**, the note *"Saved on this phone only."*, and **Clear** and **Save** buttons.
  * **Section E — About EduNest:** Logo, app version, one sentence on SDG 4, and *"Book data comes from Open Library."*
* **Navigation:** No bottom navigation. The page opens full screen from the top navigation bar on Screen 1 and needs no login.
* **Annotations:**
  1. **Back Navigation Arrow:** Returns to Screen 1.
  2. **Appearance Choices:** Changes the whole app at once, without clearing a half-filled calculator form.
  3. **Text Size Choices:** Normal follows the phone's text size. Large is about 15% bigger than that.
  4. **Background Choices:** Changes the faint pattern behind the student pages at once. Admin pages stay plain.
  5. **My Details Form:** Uses the same Student ID check as the calculator. Saved details fill in an untouched form and never replace typed text.
  6. **About Card:** Shows the version and credits the source of the book data.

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
        TEXT resource_url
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
        TEXT subjects_summary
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
   * `subjects_summary` (`TEXT`, Not Null, Default `''` — one line per subject, e.g. `Mobile Computing | 3 Cr | A (4.00)`)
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
   * `resource_url` (`TEXT`, Not Null, Default `''` — optional web link)
   * `created_at` (`TEXT`, Not Null)

> Settings and My details are not in the database. They are small personal choices, so the app keeps them with `shared_preferences`.

### 5.3 Full CRUD Operations Mapping
| Operation | SQLite Method (`database_helper.dart`) | Where Used in App |
| :--- | :--- | :--- |
| **Create (C)** | `getOrInsertStudent()`, `insertAcademicRecord()`, `insertLearningResource()` | User submits GPA calculation; Admin adds or imports a learning resource. |
| **Read (R)** | `loginAdmin()`, `getAllAcademicRecords()`, `getRecordsByStudentCode()`, `getAllLearningResources()` | User views Info resources; Admin logs in and views all student records & resources. |
| **Update (U)** | `updateAcademicRecord()`, `updateRecordAndStudent()`, `updateLearningResource()` | Student replaces a saved semester; Admin edits a record and the student's details, or updates a learning resource. |
| **Delete (D)** | `deleteAcademicRecord()`, `deleteLearningResource()` | Admin deletes a student record (and the student, if it was their last record) or removes a learning resource. |

---

## 6. Implementation

The app is built with Flutter and Dart. Screens use `setState` and plain classes, SQLite is accessed through one `DatabaseHelper` class, and all colours are in one `AppColors` class. The extracts below are copied from the source code.

### 6.1 Keeping each tab alive
**File:** `lib/main.dart`

```dart
body: IndexedStack(
  index: _selectedIndex,
  children: [
    InfoScreen(
      refreshCount: _infoRefreshCount,
      isAdminLoggedIn: _adminSession.isLoggedIn,
      onStartCalculator: () => _switchTab(_calculateTab),
      onOpenAdmin: _openAdminPortal,
      onLogout: _logoutAdmin,
      onOpenSettings: _openSettings,
    ),
    // Built on first visit only, so the API is not called at app launch
    _booksOpened ? const BooksApiScreen() : const SizedBox.shrink(),
    const CalculatorScreen(),
  ],
),
```

`IndexedStack` builds all the tabs but shows only one, so a half-filled calculator form is kept when the student visits Books. The Books tab is an empty box until it is first opened, so the API is not called at app launch.

### 6.2 Admin session and login lock
**File:** `lib/models/admin_session.dart`

```dart
bool get isLoggedIn => admin != null;

bool get isLocked =>
    lockUntil != null && DateTime.now().isBefore(lockUntil!);
```

```dart
void recordFailedAttempt() {
  failedAttempts++;
  if (failedAttempts >= maxAttempts) {
    lockUntil = DateTime.now().add(lockDuration);
    failedAttempts = 0;
  }
}
```

One object remembers who is logged in and how many logins have failed. It belongs to the main screen, not the login page, so leaving the login page does not reset the lock. Nothing is saved to disk.

### 6.3 Password check with SHA-256
**File:** `lib/database/database_helper.dart`

```dart
static String hashPassword(String password) {
  final bytes = utf8.encode(password);
  return sha256.convert(bytes).toString();
}
```

```dart
Future<AdminModel?> loginAdmin(String username, String password) async {
  final db = await database;
  final hashed = hashPassword(password);
  final result = await db.query(
    'admins',
    where: 'username = ? AND password_hash = ?',
    whereArgs: [username.trim(), hashed],
    limit: 1,
  );
  if (result.isEmpty) return null;
  return AdminModel.fromMap(result.first);
}
```

The password is hashed and compared with the stored hash, so the real password is never saved. The `?` placeholders keep user input separate from the SQL, which prevents SQL injection.

### 6.4 GPA and study hours
**File:** `lib/screens/calculator_screen.dart`

```dart
for (final row in _subjects) {
  final subjectName = row.nameController.text.trim();
  final credits = int.parse(row.creditController.text.trim());
  final point = _gradePoints[row.grade] ?? 0.0;
  totalCredits += credits;
  totalQualityPoints += (point * credits);
  subjectLines.add(
    '$subjectName | $credits Cr | ${row.grade} (${point.toStringAsFixed(2)})',
  );
}

final double gpa =
    totalCredits > 0 ? totalQualityPoints / totalCredits : 0.0;
final double roundedGpa = double.parse(gpa.toStringAsFixed(2));
int recommendedHours = totalCredits * 2;
if (gpa < 3.00) {
  recommendedHours += 4;
}
```

Each grade point is multiplied by its credit hours. The total is divided by all credits to get the GPA. Study hours are two per credit, plus four when the GPA is below 3.00.

### 6.5 Eligibility and CGPA rules
**File:** `lib/utils/academic_rules.dart`

```dart
String eligibilityForGpa(double gpa) {
  if (gpa >= 3.50) {
    return "Dean's List & Full Scholarship Eligible";
  } else if (gpa >= 3.00) {
    return 'Good Standing & Partial Aid Eligible';
  } else if (gpa >= 2.50) {
    return 'Pass - Peer Tutoring Recommended';
  } else {
    return 'Academic Support Needed';
  }
}
```

```dart
double computeCgpa(List<AcademicRecordModel> records) {
  int sumCredits = 0;
  double sumPoints = 0;
  for (final record in newestPerSemester(records)) {
    sumCredits += record.totalCredits;
    sumPoints += record.calculatedGpa * record.totalCredits;
  }
  if (sumCredits == 0) return 0.0;
  return double.parse((sumPoints / sumCredits).toStringAsFixed(2));
}
```

The calculator and the admin dashboard use the same functions, so a GPA always gives the same status. `newestPerSemester()` makes sure a semester is counted only once.

### 6.6 Deleting a record and an unused student
**File:** `lib/database/database_helper.dart`

```dart
Future<void> deleteAcademicRecord(AcademicRecordModel record) async {
  final db = await database;
  await db.transaction((txn) async {
    await txn.delete(
      'academic_records',
      where: 'record_id = ?',
      whereArgs: [record.recordId],
    );
    final remaining = await txn.query(
      'academic_records',
      where: 'student_id = ?',
      whereArgs: [record.studentId],
      limit: 1,
    );
    if (remaining.isEmpty) {
      await txn.delete(
        'students',
        where: 'student_id = ?',
        whereArgs: [record.studentId],
      );
    }
  });
}
```

Both deletes run in one transaction: either everything is saved or nothing is. If the student has no records left, the student row is removed too.

### 6.7 Calling the Open Library API
**File:** `lib/services/book_api_service.dart`

```dart
final filterParam = readableOnly ? '&has_fulltext=true' : '';
final url = Uri.parse(
  'https://openlibrary.org/search.json?q=${Uri.encodeComponent(query.trim())}$filterParam&limit=12',
);

final response = await http.get(url).timeout(const Duration(seconds: 10));

if (response.statusCode == 200) {
  final data = jsonDecode(response.body) as Map<String, dynamic>;
  final List<dynamic> docs = data['docs'] ?? [];
  return docs
      .map((item) => BookResource.fromJson(item as Map<String, dynamic>))
      .toList();
} else {
  throw Exception('API Error: Failed to fetch books (${response.statusCode})');
}
```

The app sends an HTTP GET request and turns the JSON reply into `BookResource` objects. The 10-second timeout stops the screen from loading forever when the student is offline.

### 6.8 Loading settings before the app is drawn
**File:** `lib/main.dart`

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.instance.load();
  runApp(const EduNestApp());
}
```

**File:** `lib/models/app_settings.dart`

```dart
Future<void> setThemeMode(ThemeMode mode) async {
  themeMode = mode;
  notifyListeners();
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('themeMode', mode.name);
}
```

The saved settings are loaded before `runApp`, so the app is drawn in the right theme from its first screen. `AppSettings` is a `ChangeNotifier`: `notifyListeners()` tells the app to redraw with the new theme straight away, and the choice is then saved with `shared_preferences`.

### 6.9 Reset confirmation
**File:** `lib/screens/calculator_screen.dart`

```dart
bool get _isUntouched =>
    _nameController.text == _filledName &&
    _studentIdController.text == _filledStudentId &&
    _educationLevel == _filledLevel &&
    _semester == 'Semester 1' &&
    _subjects.length == 2 &&
    _subjects.every((s) =>
        s.nameController.text.isEmpty &&
        s.creditController.text == '3' &&
        s.grade == 'A');
```

This check compares the form with the default values and the saved details. If nothing was changed there is nothing to lose, so the app shows a message instead of the "Reset Form?" dialog.

### 6.10 Emerald gradient bar
**File:** `lib/widgets/gradient_bar.dart`

```dart
Widget build(BuildContext context) {
  return DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.center,
        radius: radius,
        colors: [
          AppColors.of(context).gradientCentre,
          AppColors.of(context).gradientEdge,
        ],
      ),
      border: border,
      borderRadius: borderRadius,
    ),
    // Without a child (behind an AppBar) it fills all the space it gets
    child: child ?? const SizedBox.expand(),
  );
}
```

One small widget draws the gradient for all student headers and the SDG 4 card. The colours come from `AppColors.of(context)`, which picks the light or dark set from the current theme.

### 6.11 Drawing the background pattern
**File:** `lib/widgets/pattern_background.dart`

```dart
// Repeat the tile from the top left until the area is full.
// All lines are in one path, so lines that touch do not look darker.
final lines = Path();
final dots = Path();
for (double y = 0; y < size.height; y += tileSize) {
  for (double x = 0; x < size.width; x += tileSize) {
    lines.addPath(_tileLines(), Offset(x, y));
    dots.addPath(_tileDots(), Offset(x, y));
  }
}

final linePaint = Paint()
  ..color = lineColor
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.5
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
canvas.drawPath(lines, linePaint);
canvas.drawPath(dots, Paint()..color = lineColor);
```

Each pattern is one 120 x 120 tile. The painter copies the tile across and down until the page is full, then draws it in one faint colour. No image files are needed, and the pattern stays sharp on every screen.

---

## 7. Conclusion & Future Enhancements

### 7.1 Conclusion
EduNest supports SDG 4 (Targets 4.3 and 4.4) by putting three study tasks in one Android app: checking GPA and CGPA, planning weekly study hours, and finding free books. Students enter their results, get an eligibility status and advice, and can export a PDF report. Dark mode, larger text, background patterns and saved details let each student set up the app in a way that suits them. Administrators can view, correct and delete the saved data, manage learning resources and export a summary. The four related SQLite tables keep the main features working without internet, and only the book search and online links need a connection.

### 7.2 Limitations
* Data is stored on one device, so a student and an administrator must use the same phone.
* There is one default admin account, and its password cannot be changed in the app.
* Students do not log in. Settings and My details belong to the phone, not to a student account, and anyone who knows a Student ID can look up its saved semesters on that device.
* SHA-256 is used without a salt, which is weaker than a password hashing method such as bcrypt or Argon2.
* Eligibility is a general guide based on GPA. It is not an official scholarship decision.

### 7.3 Future Enhancements
* Weekly study reminder notifications based on the recommended study hours.
* Online database so that students and administrators can use different devices.
* Student login, and an admin page for changing passwords and adding accounts.
* Salted password hashing.
* A chart showing GPA progress across semesters.

---

## 8. References

1. United Nations. *Goal 4: Ensure inclusive and equitable quality education and promote lifelong learning opportunities for all.* <https://sdgs.un.org/goals/goal4>
2. Flutter. *Flutter documentation.* <https://docs.flutter.dev/>
3. Open Library. *Open Library developer APIs.* <https://openlibrary.org/developers/api>
4. Open Library. *Search API.* <https://openlibrary.org/dev/docs/api/search>
5. Internet Archive (online book reader opened by the app). <https://archive.org/>
6. SQLite. *SQLite foreign key support.* <https://www.sqlite.org/foreignkeys.html>
7. Dart packages used in the app, from pub.dev:
   * `sqflite` <https://pub.dev/packages/sqflite>
   * `path` <https://pub.dev/packages/path>
   * `http` <https://pub.dev/packages/http>
   * `pdf` <https://pub.dev/packages/pdf>
   * `printing` <https://pub.dev/packages/printing>
   * `crypto` <https://pub.dev/packages/crypto>
   * `url_launcher` <https://pub.dev/packages/url_launcher>
   * `shared_preferences` <https://pub.dev/packages/shared_preferences>
   * `package_info_plus` <https://pub.dev/packages/package_info_plus>
8. Development tools, from pub.dev:
   * `sqflite_common_ffi` (database tests) <https://pub.dev/packages/sqflite_common_ffi>
   * `flutter_launcher_icons` (app icon) <https://pub.dev/packages/flutter_launcher_icons>
