CLAUDE.md — Edu Result
> **Last verified against code:** 2026-11-25  
> **Living section:** Section 12 (Progress Log). Update it at the end of every session.
1. Session Protocol
   At the start of every session, read this file through the `edu-result` MCP server.
   Inspect only files relevant to the current task.
   Never invent files, methods, tables, or columns. Inspect through MCP or ask for the Supabase schema when uncertain.
   Skip basic Flutter explanations. Give direct, step-by-step instructions with exact file paths.
   Before editing a file, inspect it. Preserve existing behavior and naming; modify only responsible files and avoid unrelated refactors.
   Never claim code was tested or analyzed unless `flutter analyze` or tests were actually run and their output was inspected.
   At session end, update Section 12. If MCP is read-only, provide the updated block for the developer to paste.
   Report modified files and remaining issues.
2. Project Overview
   Purpose: School and madrasa result-management app for Bangladesh. Admin approves teachers, configures class/subject mark distributions, and publishes results. Teachers enter marks for their assigned class-subjects.
   Package: `result_management_system`
   Scope: Classes 1–10. No sections or groups. Classes 11–12 are out of scope for now; `MarkRules` is an extension point.
   Roles: Admin and teacher only. No student login, student dashboard, or public result search. A `student` role may exist in RLS; ignore it in the app.
   Platforms: Android, Windows, Web, and later iOS. Never build mobile-only layouts; keep UI responsive.
   UI language: Bangla/English mix, consistent with existing screens.
   PDF: Bangla output requires a bundled Bengali font.
3. Tech Stack
   Concern	Current choice / status
   Framework	Flutter; Dart `^3.11.1`
   State management	`flutter_riverpod ^3.3.2`; use Riverpod 3 `Notifier` / `AsyncNotifier`, not `StateNotifier` in new code
   Backend	`supabase_flutter ^2.18.3` — Auth, PostgreSQL, RLS, Realtime
   Navigation	`go_router ^14.8.1` is a dependency but not wired yet; `app/router.dart` is empty and current code uses `Navigator.push`
   PDF	`pdf`, `printing`
   Offline (planned)	Drift (SQLite) with a custom sync service; see Section 9
   Do not upgrade or add dependencies without explaining the reason.
4. ### No Assumptions (verify before writing)
### Delivery Workflow (hard rules, broken on 2026-11-30; never repeat)
- Before writing a new UI/PDF/report feature, list the files to create (one responsibility each, max ~80 lines) and wait for approval. Never write one big file and split it afterwards.
- Right before giving any Find/Replace, re-read the CURRENT file through MCP. Never write a Find string from memory of an earlier message; the developer may have edited the file since.
- A full file is allowed only when it is new, or when the developer asks for it and it is under ~100 lines. Otherwise give Find/Replace only.
- Sectioned outputs (PDF, reports) follow one pattern: a `*_layout.dart` constants file, one file per section, and a thin builder that assembles them. Reference: `features/result_view/services/pdf/`.
- One file per step. Wait for confirmation before the next one.
- Never write an import, class name, method, field, provider, or file path from memory or guesswork.
- Before using any existing symbol, open the file that defines it through MCP and confirm it exists and its exact signature.
- Write each import path only after confirming the file that defines the symbol.
- If something cannot be verified, say so and ask. Do not fill the gap with a guess.
- Never state that code was analyzed, compiled, or tested unless the output was actually seen.

### Professional Code Delivery (small files, one responsibility)
- One widget or one responsibility per file. Split before writing, not after.
- Target at most ~80 lines per widget file. If a file would exceed ~100 lines, propose a file split first and wait for approval.
- Change only what was asked. Do not rewrite a whole file for a small change; show the exact changed part (find this → replace with this), unless a new file is needed.
- Deliver one file per step, with its exact path. Do not send many files in one message.
- Do not add features, constants, or behavior the user did not ask for.
- Before delivering, list the files it depends on and confirm each import against the real file.
5. Architecture and Code Standards
   Feature-first structure
   Use Clean Architecture with feature-first folders:
```text
features/<feature>/
  data/
    datasources/       # Supabase / external calls
    models/            # DTOs and fromJson
    repositories/      # Repository implementations
  domain/
    entities/ or models/
    repositories/      # Abstract contracts
    services/          # Pure business logic
  presentation/
    providers/
    controllers/
    screens/
    widgets/
```
Architecture rules
Keep UI, state management, business logic, repositories, and data sources separate.
No business logic or Supabase calls inside widgets/screens.
Database flow: `Notifier → domain repository interface → data source → Supabase`.
Domain must not import Flutter or Supabase.
Keep pure logic (GPA, grades, merit, mark validation) in `domain/services/` so it can be unit-tested.
Prefer small reusable widgets and one responsibility per file.
Respect existing names; do not rename working files unless asked.
Legacy exception: `features/action_management/screen/...` contains nested data/domain/providers folders inside `screen/`. Do not copy this structure for new code.
Dart / Flutter documentation and formatting
Write comments and documentation in professional, clear English suitable for team handover.
Use `///` Dartdoc for public classes, methods, providers, repositories, and important APIs.
Explain why for complex logic (GPA, merit, partial-save, sync); avoid comments that merely restate code.
Follow official Dart formatting: 2-space indentation, consistent blank lines, trailing commas in multiline arguments/collections, and clean imports.
Use descriptive names, focused methods, and avoid duplicated logic, deeply nested conditions, or unnecessarily compressed code.
Include `// --- Section Name ---` dividers in long `build()` methods and controllers where useful.
Keep strict null safety. Do not let `dynamic` or `Map<String, dynamic>` leak beyond data sources; convert to typed models at the repository boundary.
Dispose every `TextEditingController`, `FocusNode`, `ScrollController`, and `StreamSubscription`; use `ref.onDispose` in Riverpod.
Handle loading, error, and empty states on every async screen.
After `await`, check `mounted` / `ref.mounted` before using context or state.
Use `select` and `const` to limit rebuilds. Do not do work inside `build()`.
Aim for zero `flutter analyze` issues.
When a full implementation is requested, provide complete production-quality code, correct file paths, consistent imports/types/signatures, and no unrequested placeholders. Review for likely compile-time errors before delivery.
5. Design Tokens and Responsive UI
   Token	Location	Status / guidance
   `AppColors`	`lib/core/constant/app_colors.dart`	Exists; has legacy aliases (`primaryGradientStart`, `authBtnStart`, `StatusCard`, etc.). Do not add aliases. Gradually migrate usages to `primary` / `gradientStart`.
   `AppTypography`	`lib/core/constant/app_text_styles.dart`	Exists (file name differs from class). Some styles use `Colors.black87` / `Colors.grey` and a Poppins family not declared in `pubspec`; fix when touched.
   `AppSpacing`	`lib/core/constant/app_spacing.dart`	Missing. Create first; include `xs/sm/md/lg/xl/xxl`, plus `AppRadius` and breakpoints.
   Rules:
   No magic numbers for padding, margin, gaps, `SizedBox`, or radius; use `AppSpacing.*`.
   No inline `Color(0xFF...)` or inline `TextStyle(fontSize: ...)`; use `AppColors` / `AppTypography` and `copyWith` when needed.
   `main.dart` currently seeds `ThemeData` with `Colors.deepPurple`; theme should derive from `AppColors.primary`.
   Avoid fixed widths/heights. Use `LayoutBuilder` and breakpoints; wide tables may scroll horizontally.
6. Authentication and Roles
   Login/signup supports email or Bangladeshi mobile (`+8801XXXXXXXXX`, normalized) with password only; no OTP.
   Signup creates `profiles(role = teacher, approval_status = pending)` and a `teacher_profiles` record. Do not auto-login after signup.
   Route: `AuthGateScreen → LoginScreen → AuthRoleRouter` (admin → `AdminScreen`, teacher → `TeacherDashboardScreen`).
   Pending or rejected teachers must never reach the dashboard.
   Approval status is separate from optional profile completion; incomplete optional profile information must not block an approved teacher.
   Known P0 gap: `_getRoleForUser()` reportedly checks only role, not `approval_status = 'approved'`. Verify `auth_controller.dart` / `auth_repository_impl.dart`; enforce approval on both client and RLS.
7. Supabase Database and RLS
   7.1 Verified schema (confirmed 2026-11-25)
   Only the following table definitions are verified. Any other table or column remains unconfirmed; request the actual schema before writing SQL.
   `classes`
   Column	Type
   `class_id` (PK)	`bigint`
   `class_name`	`text`
   `created_at`	`timestamptz`
   `subjects`
   Column	Type
   `subject_id` (PK)	`bigint`
   `subject_name`	`text`
   `created_at`	`timestamptz`
   `class_subjects`
   Column	Type
   `class_subject_id` (PK)	`bigint`
   `class_id` (FK → `classes`)	`bigint`
   `subject_id` (FK → `subjects`)	`bigint`
   `mcq_max`	`numeric`
   `written_max`	`numeric`
   `practical_max`	`numeric`
   `created_at`	`timestamptz`
   `institution_settings` (verified 2026-11-29)
   Column	Type
   `id` (PK, always 1)	`smallint`
   `institution_name`	`text`
   `address`	`text`
   `principal_name`	`text`
   `updated_at`	`timestamptz`
   Single-row table. RLS: SELECT for authenticated; INSERT/UPDATE only `is_admin()`; no DELETE.
   Schema notes:
   PK names are `class_id`, `subject_id`, and `class_subject_id`; these tables do not have a plain `id` column.
   `classes` has no numeric class column. App code parses the number from `class_name` via `MarkRules.classNumberFromName`. Proposed schema improvement: add `class_number int`.
   The `*_max` columns are `numeric`, so decimals are possible in the database. `MarkService.fetchMarkConfiguration` currently casts them with `.toInt()`, which truncates decimals; fix if decimal maximum marks are required.
   Join pattern: `class_subjects cs JOIN classes c ON c.class_id = cs.class_id JOIN subjects s ON s.subject_id = cs.subject_id`.
   7.2 Other tables and marks contract (unverified / inferred)
   The following table list is inferred and must be checked against the live schema before SQL or implementation assumes it:
   `profiles`, `teacher_profiles`, `teacher_classes`, `teacher_class_subjects`, `students`, `examinations` (UUID `id`), `marks`, and `activity_logs`, plus the verified tables above.
   Reported marks contract (confirm against schema before relying on it):
   Upsert key: `student_id`, `class_subject_id`, `examination_id`.
   Mark columns: `mcq_marks`, `written_marks`, `practical_marks`, `created_by`, `updated_at`.
   7.3 Database safety and policy risks
   Supabase is the source of truth.
   Never disable RLS or assume column names/types. Explain schema changes before proposing them.
   Multi-step writes (assign/remove teacher class-subject) must use a PostgreSQL RPC so the operation is transactional.
   Admin statistics must use `count: CountOption.exact`, not `select('*')`.
   Open RLS risks from policy export (P0):
   `marks` update/select policies reportedly use `true`, allowing any authenticated user to change/read any marks. Restrict to assigned teachers or admins.
   `marks` insert checks only `created_by = auth.uid()`; also verify that the class-subject is assigned to the teacher.
   `teacher_profiles` insert has `WITH CHECK true`; require `user_id = auth.uid()`.
   `class_subjects` insert/delete is reportedly allowed for teachers; restrict to admin.
   Duplicate/overlapping policies exist on `teacher_classes` and `students`; consolidate them.
   7.4 Secrets and configuration
   `main.dart` currently hardcodes the Supabase URL and publishable key. The publishable key is designed to be public and RLS protects data, but move both values to `--dart-define` or environment configuration. Never include a `service_role` key in the app.
8. Mark Entry and Result Management
   8.1 Mark entry (implemented in `features/mark_entry`)
   Expected behavior:
   Existing marks open in VIEW mode. An explicit Edit action switches to EDIT mode.
   Show a component column only when its configured maximum is greater than zero. Admin configures values in `class_subjects`; `MarkRules` provides defaults only.
   Empty marks are allowed (partial entry). Each entered value must satisfy `0 <= value <= max`. A value for a component whose maximum is zero is invalid.
   Decimal marks are currently allowed (`num`); confirm this product decision.
   Partial save: skip students with no entered marks; save a student with any entered component and store the remaining components as `null`.
   If any student has a validation error, block the entire save and list the errors.
   Total is the sum of entered components only.
   Known issues to address when touching the feature:
   `MarkService` is a static class calling Supabase directly, bypassing the repository. Move access behind `MarkEntryRepository`.
   `mark_entry_controller.dart` (old `StateNotifier`), `mark_entry_repository_impl.dart`, `MarkValidator`, and `MarkCalculator` are unused or partially wired. Confirm references before adopting or deleting them.
   Class ID is parsed from class name using `MarkRules.classNumberFromName` / `_parseClassId`, with fallback to class 1 or “all fields”. Pass `classId` explicitly instead.
   “Done” only toggles mode; there is no dirty-state warning for unsaved edits.
   8.2 Result calculation and publication (not started / incomplete)
   `grade_calculator.dart`, `merit_calculator.dart`, and `supabase_result_repository.dart` are empty.
   The following is a proposed default grade scale, editable by admin later; verify it against board rules before treating it as final:
   Marks (%)	Grade	GPA
   80–100	A+	5.00
   70–79	A	4.00
   60–69	A-	3.50
   50–59	B	3.00
   40–49	C	2.00
   33–39	D	1.00
   0–32	F	0.00
   Business rules proposed:
   Any subject F → overall GPA `0.00` and status “Failed”.
   Merit order: total descending, then GPA, then roll. Failed students receive no merit position.
   Result status flow: `Draft → Pending Review → Approved → Published`.
   Approved/published results lock teacher edits.
   Current UI / export gaps:
   `ResultListTable` and `ManageResultsScreen` currently show dummy data. Replace with real joins across marks, `class_subjects`, and students.
   `PdfService.showPdfPreview` exports only a class summary and uses hardcoded parameters.
   `PdfGoogleFonts` is used for fonts and fails offline. Bundle Noto Sans Bengali in `assets/`.
   Excel export using the `excel` package has not started.
   Naming convention: `Result_<Class>_<Exam>_<Year>.pdf` / `.xlsx`.
9. Offline Strategy (decision: Drift / SQLite)
   PostgreSQL is a server database and cannot be embedded in a Flutter app. Use SQLite locally. Drift is selected because it is type-safe, supports Android/iOS/Windows and Web via WASM, and integrates with Riverpod streams.
   Alternatives considered:
   PowerSync: managed sync engine and official Supabase partner; less custom code, but adds a service and cost. Reconsider only if conflict handling becomes too complex.
   Hive / Isar: weaker fit because relational queries and marks joins are needed.
   First-release scope
   Offline writes: mark entry only.
   Cache reference data read-only: students, class-subjects, examinations, and teacher assignments.
   Admin approval, assignments, and grade setup remain online-only.
   A cached role may allow opening the app offline; writes requiring a valid token wait in the queue.
   Proposed design
```text
UI → Notifier → Repository (domain interface)
                  ├─ LocalDataSource (Drift)  ← UI reads here
                  └─ RemoteDataSource (Supabase)

SyncService: push queue + pull delta
Local tables: local_marks (+ sync_status), sync_queue, cache_* reference data
```
`sync_status` values: `synced`, `pending`, `error`, `conflict`.
Save to Drift first, enqueue the write, and show “saved offline”.
Push on connectivity restoration, app resume, or manual “Sync now”; use exponential backoff.
Pull records where `updated_at > last_pulled_at`.
Never overwrite conflicts silently. If server `updated_at` is newer, mark a conflict and let the user choose local or server data.
Dispose the Drift database and stream subscriptions in provider `onDispose`.
Prerequisite: finish the mark-entry repository refactor (Section 8.1) before implementing Drift.
10. Testing
    Add tests alongside each feature, not as a later retrofit:
    Unit tests for domain services: mark validation, grade, GPA, merit, and sync conflict rules.
    Repository tests using fakes.
    Provider tests using `ProviderContainer`.
    Widget tests for mark entry and login.
    There are currently no tests.
11. Repository Hygiene Backlog
    Do cleanup only in a dedicated, small commit. Do not mix cleanup with feature work.
    Duplicate / dead / inconsistent files
    `assigned_card_Item.dart` vs `widgets/assigned_card_item.dart`
    `recent_acitivity_list_old.dart`
    `recent_acitivity_list.dart` (typo)
    `edit_assign_sub&class_screen.dart` and `assign_subject&class/` (ampersands in paths)
    `SubjectListScreen.dart`
    `signUpForm.dart`
    `authInput_decoration.dart` (non-snake_case)
    Two copies each of `app_snackbar.dart`, `class_card.dart`, and `subject_chip.dart`
    Confirm references before deleting or renaming anything.
    Empty / planned folders
    `core/database`
    `core/network`
    `core/errors`
    `features/class`
    `features/section` (sections are out of scope; delete after confirming references)
    `app/theme*`
    UI issue
    Admin dashboard “Quick Actions” section title currently reads “Recent Activities” in `admin_screen.dart`.
12. Progress Log (update every session)
    Done
    Auth: login, signup, session restore, and role routing (approval check still missing).
    Admin dashboard: stat cards, quick actions, and realtime recent activities.
    Teacher ↔ class/subject assignment: list, edit, and delete on admin and teacher sides.
    Mark entry: view/edit, partial save, validation, and upsert.
    PDF class-summary preview (parameters are hardcoded).
    Next — priority order
    P0 Security: enforce approval check at login and tighten RLS (Section 7).
    P0 Correctness: pass `classId` directly and add dirty-state warning in mark entry.
    Foundation: create `AppSpacing`; wire theme to `AppColors`; fix `AppTypography` defaults and font.
    P1 Core result: implement `GradeCalculator`, `MeritCalculator`, and `SupabaseResultRepository`; replace dummy result data.
    P1 Admin: teacher approval UI (pending/approved tabs); result approval screen and `result_status` table; grade setup screen. Confirm schema before creating/using `result_status`.
    P2: move `MarkService` behind repository, then implement Drift offline sync; real-data PDF with bundled font; Excel export.
    P3: enable GoRouter with role guards; use count queries; add assignment RPC; complete Section 11 cleanup.
    Open Questions
    Are decimal marks allowed?
    What is the optional (4th) subject GPA rule?
    Is there one grade scale or one per institution?
    Is multi-institution (multi-tenant) support required?
    Last Session
    Date: 2026-11-25
    Work: CLAUDE.md rebuilt from code scan; no source files changed.
---
Quick Rules for Every Code Change
Inspect the relevant existing files and schema first.
Change only the files responsible for the requested task.
Keep architecture boundaries, responsive layouts, design tokens, and professional English documentation.
Preserve current behavior unless the requested change requires otherwise.
Run analysis/tests only when possible, and report the actual result honestly.
Update Section 12 before ending the session.

Last Session
Date: 2026-11-29
Corrections:
- `DB_SCHEMA.md` is NOT the live DB. Live uses `marks` (mcq_marks/written_marks/practical_marks) and `class_subjects.mcq_max/written_max/practical_max`. No `is_absent`. Live `result_status` constraint unverified.
- `AppSpacing`, `AppRadius`, `AppBreakpoints` exist in `core/constant/app_spacing.dart`.
  Done (verify applied):
- `admin_result_screen.dart`: `@overridew` fixed; added `AdminResultExamSelector`.
- `ResultPublishBar`: `isPublished` param, "Already Published" green disabled state; wired in `result_sheet_section.dart`.
- Admin result overview now real data (no new tables/RPC): `result_view/domain/models/class_result_summary.dart`, `domain/services/class_result_calculator.dart`, `presentation/providers/admin_result_providers.dart`, `widgets/class_result_table.dart`, `class_result_details_screen.dart` (now takes classId + className), `class_result_list.dart` rewritten (`_openResults(context, classId, className)`).
- Rules: pass mark = `GradeScaleValidator.passMark(grade_scales)`; fail if any subject below it; GPA = avg subject points (0.00 if fail); overall grade from GPA; merit = total desc, GPA desc, roll; failed = no merit. Stats shown only for published classes.
- `class_result_table.dart`: `_endSpace` added to fix right overflow (hot restart if still showing).
  Known issues / not done:
- `ExamInfoBanner` still hardcoded ("Annual Examination 2026").
- Card Total shows 0 for unpublished classes.
- `ResultListTable` (dummy) still used by `TeacherResultScreen`; do not delete yet. Dead/dummy: `admin_result_list_tbl.dart`, `result_view_screen.dart` (confirm with Find usages).
- `ResultApprovalMarkEntryScreen`: `_dummyResultData` list and Pending/Approved stat cards still dummy.
- `publishResult` does not block re-publishing server-side.
- Old `ClassResultRepository`/`ClassResultModel` point to non-existent `class_results` table; remove.
- flutter analyze NOT run on any of the above.
  Next
- Run flutter analyze, fix errors; replace dummy list in approval screen; real ExamInfoBanner; server-side already-published check; verify live `result_status` constraint; P0 security items.
- Last Session
  Date: 2026-11-30
  Done:
- Institution feature layering fixed: `InstitutionInfo` now only in `domain/models`, repository impl in `data/repositories`, duplicate dialog and old files removed. Only `presentation/widgets/institution_form_dialog.dart` remains.
- Settings icon (ClassResultDetailsScreen -> InstitutionFormDialog) fixed. Root cause was Supabase, not Flutter: `authenticated` had no SELECT/INSERT/UPDATE grant on `institution_settings` (HTTP 403). Granted select/insert/update to `authenticated`; revoked truncate/references/trigger from `anon` and `authenticated`.
- `institutionProvider` uses `retry: (retryCount, error) => null` so errors surface instead of being retried silently.
- `ClassResultTable` is centered and `ClassResultDetailsScreen` uses full window width (table grows with subject count).
- Live columns verified for `students` (student_id, roll_number, student_name, class_id, is_active), `marks`, `examinations`.
  Known issues / not done:
- Print / Save PDF still disabled (`onPrint`/`onSavePdf` = null). `PdfService` and `ResultActionButtons` still hardcoded; institution not yet used in PDF; Bengali font not bundled.
- `marks` and `students` queries hit the 1000-row default limit; large classes can lose marks and show false fails. Needs pagination.
- Grants for `result_status` and `grade_scales` not verified. `result_status` unique constraint (examination_id, class_id) not verified.
- `classResultOverviewProvider`: grade scales future is not awaited for unpublished classes (possible unhandled error).
- `PrintHeaderWidget` still stores institution data in SharedPreferences; dead files: `ClassResultRepository`, `ClassResultModel`, empty result_view data/domain files.
- Verify `_editInstitution` in class_result_details_screen.dart has the `ref.invalidate(institutionProvider)` step applied.
- flutter analyze: no institution/result_view issues in the pasted partial output; full output not seen.
  Next
- Verify grants (result_status, grade_scales), then fix marks pagination, then wire Print/Save PDF with institution data and a bundled Bengali font, then dead-file cleanup.