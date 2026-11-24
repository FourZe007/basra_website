---
name: basra-add-company
description: >-
  Step-by-step checklist for adding a new company (PT) to BASRA Website across
  authentication, SharedPreferences, company switchers, report endpoints, and
  logo assets. Use when the user asks to add a new PT/company to Pilih Perusahaan
  or company authorization.
---

# BASRA Add Company (PT) Workflow

Follow this checklist whenever adding a new company code (PT) to `basra_website`.

## 1. Confirm Company Details
1. Verify the exact **PT code** returned in Login API `DataDT[].PT` (case-sensitive, e.g., `RM`).
2. Confirm the **full company name** (e.g., `RODA MEGAH`).
3. Confirm the **logo asset path** under `assets/images/` (note case sensitivity on web servers; verify the file exists in `assets/images/`).
4. Confirm which **Report export endpoint** group the PT uses in `ListReportController.PostLaporan` (`/crapi/Report/` vs `/Report/`).

## 2. Update Auth & SharedPreferences
1. Edit `lib/core/models/AuthModel/Auth_Model.dart`:
   - Add the PT code to `companyList` and `accessGranted`.
   - Add a static auth flag (e.g., `static bool rmAuth = false;`) and reset it in `resetAuth()`.
   - Sync the flag in `updateBasedOnDataDT(...)` and persist/reset it in `saveDataToSharedPreferences(...)`.
2. Edit `lib/core/providers/Provider.dart`:
   - In `MenuState.readCompanyAuthorization()`, read `prefs.getBool('<PT>') ?? false` and add `'<PT>'` to `companyAuthorization`.

## 3. Update Company Switchers & UI
1. Edit `lib/core/views/components/home_menu.dart`:
   - Add hook state (`useState(false)`), sync from `Auth.<pt>Auth` / `SharedPreferences`, and add a `_buildMenuIcon(...)` entry with logo, PT code, and full name.
2. Edit `lib/core/views/components/collapsible_sidebar.dart`:
   - Add the PT code to `_companyCodes`, `_companyFullNames`, `_logoForCompany(...)`, and `_companyAccess` inside `_loadCompanyName()`.

## 4. Update Report Export Routing
1. Edit `lib/core/controller/ReportDashboardController/ListReport_controller.dart`:
   - Add the PT code to the appropriate `if` branch in `PostLaporan(...)` so report exports resolve to the right server path.

## 5. Verify
1. Run `flutter analyze` on all modified files:
   ```powershell
   flutter analyze lib/core/models/AuthModel/Auth_Model.dart lib/core/providers/Provider.dart lib/core/views/components/home_menu.dart lib/core/views/components/collapsible_sidebar.dart lib/core/controller/ReportDashboardController/ListReport_controller.dart
   ```
