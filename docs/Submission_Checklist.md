# EduNest: Submission Checklist

**Course:** ISB26603 – Mobile and Ubiquitous Computing
**Lab group and group number:** [FILL IN]
**Group members:** [FILL IN: name and Student ID of each member]
**Video link:** [FILL IN]

Tick an item only when it is really done.

---

## 1. Screenshots for the report

Demo admin login: `admin` / `admin123`

Take these in Light mode with Normal text and the Geometry background, unless the item says something else.

### 1.1 Normal screens

- [ ] App icon on the phone's home screen
- [ ] Info page with the top navigation bar closed
- [ ] Info page with the top navigation bar open, logged out (**Admin Login**, **Settings**)
- [ ] Info page with the top navigation bar open, logged in (**Admin Dashboard**, **Logout**, **Settings**)
- [ ] Info page showing a resource with the **Read / Open Link** button
- [ ] Books page with search results
- [ ] Book details dialog with the summary
- [ ] Calculate page with the form filled in
- [ ] "Reset Form?" question (**Cancel** / **Reset**)
- [ ] "Semester Already Saved" question (**Cancel** / **Replace**)
- [ ] Result page with GPA, CGPA and subjects
- [ ] Student PDF report preview
- [ ] "My Saved Semesters & CGPA" dialog with results
- [ ] Settings page: **Appearance**, **Text size** and **My details**
- [ ] Settings page: **Background** choices with their previews
- [ ] One student page with the **Geometry** background
- [ ] One student page with the **Circles and Stripes** background
- [ ] One student page with the **Circuit** background
- [ ] Settings page scrolled down to **About EduNest**
- [ ] Admin login page
- [ ] Admin dashboard, **Student Records** tab with **View subjects** open
- [ ] Edit record dialog
- [ ] Delete confirmation dialog
- [ ] Admin dashboard, **Resources** tab
- [ ] Add resource dialog
- [ ] Import Book dialog with API results
- [ ] Admin summary PDF preview

### 1.2 Dark mode

Choose **Dark** in Settings first. Take at least three.

- [ ] Info page
- [ ] Calculate page with the form filled in
- [ ] Result page
- [ ] Settings page with **Dark** selected
- [ ] Admin dashboard

### 1.3 Error messages

| Done | Screenshot | How to get it | Message shown |
| :---: | :--- | :--- | :--- |
| [ ] | Empty field | Clear **My details** in Settings. Calculate: leave everything blank and tap **Calculate & Save Result**, then scroll up | "Full name is required." and "Please fix the highlighted errors before calculating." |
| [ ] | Invalid Student ID | Calculate: enter `123` as the Student ID and save | "Enter a valid numeric Student ID (6-12 digits)." |
| [ ] | Wrong password | Admin login: enter a wrong password once | "Invalid username or password. (2 attempt(s) remaining)" |
| [ ] | Lockout | Admin login: enter a wrong password 3 times | "3 failed attempts detected. Login locked for 15 seconds." |
| [ ] | API offline | Turn on airplane mode, then search in Books | "Unable to fetch books from Open Library API. Check your internet connection." |

### 1.4 Success messages

These disappear after about 4 seconds, so take the screenshot quickly.

| Done | Screenshot | How to get it | Message shown |
| :---: | :--- | :--- | :--- |
| [ ] | Saved | Save a valid calculation | "Calculation completed and saved to SQLite database!" |
| [ ] | Updated | Admin: edit a record and tap **Save Changes** | "Student record updated successfully!" |
| [ ] | Deleted | Admin: delete a record and confirm | "Student record deleted from database." |
| [ ] | Form reset | Calculate: type something, tap **Reset**, then **Reset** again | "Form has been reset." |
| [ ] | Form already empty | Calculate: tap **Reset** on an untouched form | "The form is already empty." |
| [ ] | Details saved | Settings: enter your details and tap **Save** | "My details saved." |
| [ ] | Logged out | Admin: tap **Logout** | "Logged out of Admin Portal." |

---

## 2. Demo video script (3 minutes maximum)

**Before recording:** connect to the internet, save one semester for a sample student, log out of admin, choose Light and the Geometry background in Settings, clear **My details**, and use sample names only.

| Time | Part | Show on screen | Say |
| :--- | :--- | :--- | :--- |
| 0:00 – 0:20 | Problem and SDG 4 | Info page | "Many students find it hard to track their GPA, plan study time and afford textbooks. EduNest supports SDG 4, Quality Education, by helping with all three in one app." |
| 0:20 – 1:00 | User flow | Tap **Start GPA & Study Calculator**. Save once with a blank name to show the error, then fill in the form and save. Show the result. | "The app checks the input, calculates GPA, weekly study hours and scholarship eligibility, and saves the result in SQLite." |
| 1:00 – 1:15 | Saved semesters | Open **View My Saved Semesters & CGPA** and check the Student ID | "Students can look up past semesters. The CGPA counts each semester once." |
| 1:15 – 1:35 | Settings and dark mode | On Info, tap the logo, then **Settings**. Choose **Dark** and the **Circuit** background, go back to Info, then return to Settings and choose **Light**. | "Settings has dark mode for studying at night, larger text, background patterns, and saved details that fill in the calculator." |
| 1:35 – 2:15 | Admin CRUD | Tap the logo, then **Admin Login**. Open **View subjects**, edit a GPA, add a resource, delete a record, then tap **Back to main page** to show the new resource. | "The admin area is separate and protected by a hashed password. Admins can view, update and delete records, and add resources that appear on the Info page." |
| 2:15 – 2:50 | Advanced features | Books search and **Details**. Student PDF. Admin **Import API Book** and summary PDF. | "Advanced features are live book search from the Open Library API, importing books into SQLite, and PDF export for students and admins." |
| 2:50 – 3:00 | Closing | Info page | "EduNest makes study planning and free books easier to reach. Thank you." |

- [ ] Practised with a timer (under 3:00)
- [ ] Recorded, with clear sound and readable text
- [ ] Uploaded, and the link opens for someone who is not signed in to your account

---

## 3. Submission items

- [ ] Tested on a real Android phone
- [ ] Report exported as **PDF or Word**, named `<<Lab Group_Group No.>>`: [FILL IN]
- [ ] Report includes the wireframes, flow diagrams, ERD, screenshots, code extracts, conclusion and references
- [ ] Source code ZIP made **after** running `flutter clean`
- [ ] ZIP opened on another computer, and `flutter pub get` then `flutter run` works
- [ ] Video link added to the report: [FILL IN]
- [ ] Group number and all member names added to the report: [FILL IN]
- [ ] Presentation slides ready, and every member can explain their part of the code
- [ ] Everything uploaded to VLE **before the deadline**
