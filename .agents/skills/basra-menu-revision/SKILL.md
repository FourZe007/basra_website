---
name: basra-menu-revision
description: >-
  Step-by-step workflow for adding, restoring, or revising BASRA Website menus
  and EntryLevelID / per-PT access rules without introducing nested-if spaghetti.
  Use when the user asks to revise menu visibility, add/restore a dashboard or
  sidebar item, or adjust access by EntryLevelID or company (STSJ, SAMP, etc.).
---

# BASRA Menu Revision Workflow

Follow this checklist whenever revising menu visibility or adding/restoring menus in `basra_website`.

## 1. Clarify Scope Before Editing
1. Confirm the **target category** (`DASHBOARD`, `AUTHORIZATION`, `INFORMATION`, `TOOLS`; remember `SALES ACTIVITY` is web-restricted to `'53'`, `'00'`, and `'41'` on `STSJ` only).
2. Confirm **per-PT scoping** (e.g., `STSJ` vs `SAMP` vs all PTs) and whether the user's `DataDT` has different `EntryLevelID` values per PT (requiring `loginEntryLevelId`).
3. Confirm whether the menu is gated by backend `subHeaderList` codes, `companyAuthorization`, or a synthetic `MenuAccessPolicy` code.

## 2. Update Policy First (Single Source of Truth)
1. Edit `lib/core/config/menu_access_policy.dart`:
   - Add role/access-code constants at the top of `MenuAccessPolicy`.
   - Update flat boolean getters and `canViewDashboardItem` / `canViewCategory` / `canViewItem`.
   - Ensure `resolveInitialMenu` and `resolveActiveMenu` never trap the user on a restricted category.

## 3. Wire UI Declaratively (No Nested-If)
1. **Main menu panel**: Add or update the entry in the declarative list (e.g., `_dashboardEntries` in `lib/core/views/components/dashboard_menu.dart` or `_activityEntries` in `lib/core/views/components/activity_menu.dart`).
2. **Sidebar**: Mirror the entry in `_catalog` in `lib/core/views/components/collapsible_sidebar.dart` using the exact `routeName` and `accessCode` expected by `MenuAccessPolicy`.
3. **Target page (if external/Power BI)**: Ensure the destination page in `lib/external_web/pages/` has a themed `AppBar` with a back button returning to `RoutesConstant.menu`.

## 4. Test & Verify
1. Add or update test cases in `test/core/config/menu_access_policy_test.dart` covering:
   - Target `EntryLevelID` across each relevant PT (including differing per-PT `DataDT` `EntryLevelID`s with `loginEntryLevelId`).
   - Non-regression for `EntryLevelID` `'50'` (booking-only), `'53'`/`'00'` (Sales Activity), and standard levels.
2. Run verification commands:
   ```powershell
   flutter test test/core/config/menu_access_policy_test.dart
   flutter analyze lib/core/config/menu_access_policy.dart lib/core/views/components/dashboard_menu.dart lib/core/views/components/collapsible_sidebar.dart test/core/config/menu_access_policy_test.dart
   ```
