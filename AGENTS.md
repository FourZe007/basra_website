# BASRA Website Guidelines

## Menu Access & Restriction Architecture
- **Single Source of Truth**: All menu visibility, category access, initial menu resolution, and active-menu fallback logic MUST live in `lib/core/config/menu_access_policy.dart` (`MenuAccessPolicy`).
- **No Nested-If Spaghetti in Widgets**: Do NOT add ad-hoc `if (entryLevelId == '...')` chains inside UI components (`dashboard_menu.dart`, `activity_menu.dart`, `collapsible_sidebar.dart`, `menu_pages.dart`, etc.). Keep menu definitions data-driven (declarative entry lists filtered via `MenuAccessPolicy`).
- **Sales Activity Web Restriction**: The `SALES ACTIVITY` category on web is restricted to `EntryLevelID` `'53'` and `'00'` across all PTs, plus `'41'` exclusively when active company is `STSJ` (moved to the mobile BASRA app for encryption for other roles). Do NOT re-enable `SALES ACTIVITY` for other levels; any web dashboard menus added or restored for other levels belong under `DASHBOARD`.
- **Per-PT `EntryLevelID` vs `LoginEntryLevelID`**:
  - Switching companies in `home_menu.dart` or `collapsible_sidebar.dart` overwrites `EntryLevelID` (both `MenuState.entryLevelId` and `SharedPreferences['EntryLevelID']`) with the target company's `DataDT.accessId` (required for `/api/Login/Privilege`).
  - Always use `LoginEntryLevelID` (`MenuState.loginEntryLevelId` / `SharedPreferences['LoginEntryLevelID']`) when an access rule applies to a user's primary login role across multiple PTs (e.g., `EntryLevelID = '36'` switching between `STSJ` and `SAMP`).
  - Always `await` `prefs.setString(...)` before reading back from `SharedPreferences` during company switches.
- **Locked, Not Hidden**: The sidebar lists every category for every user. A category without access shows a lock icon (`canViewCategory` is false); only the items inside categories are hidden. Always build `headerList` with `MenuAccessPolicy.allowedCategories`.
- **Ganti Koordinat** (temporary name): a `TOOLS` item for every user whose active company is `STSJ` (booking-only level `50` excluded). It needs no menu privilege and unlocks `TOOLS` by itself. Its data comes from `lib/ganti-koordinat/services/koordinat_service.dart` (`SIS/Customer/BrowseCoordinate` and `ModifyCoordinate`).
- **Company Scoping**: Company-specific menus must remain strictly scoped to their **active** company so menus never merge across PTs. Being authorized for a PT is not enough. FPM dashboards, Import Excel, Booking Service, and `Dashboard Sparepart SAMP` open only on `SAMP`; `Dashboard Sparepart STSJ` and the Approval Dashboard (`203`, hardcoded to STSJ data) only on `STSJ`.
- **Route Guard**: List every company-specific route in `MenuAccessPolicy.companyScopedRoutes` and give its `GoRoute` `redirect: _guard(...)` in `lib/router/router.dart`, so typing the URL cannot bypass the menu rules.
- **Privileged Routes**: Every menu page is listed in `MenuAccessPolicy.privilegedRoutes` with its access code(s) and uses the same `_guard`. Add each new page there; sub-routes inherit their parent's guard.
- **Company Switching**: Resolve the target PT's level with `MenuState.findCompanyAccess`, fetch privileges, and change company state only if access is non-empty.

## Persistent Shell & Company-Switch State Sync
- **Reactive Shell State (`AppShell` / `CollapsibleSidebar`)**: `CollapsibleSidebar` lives inside a GoRouter `ShellRoute` (`AppShell`) and remains mounted across route changes (`/` ↔ `/menu` ↔ feature pages). Never rely solely on one-time `initState()` reads from `SharedPreferences` for active company UI; always read reactively from `PtModel` (`getPT`) and `MenuState` (`getCompanyName`).
- **Use Notifying Setters for Company Changes**: Always update the active company via `PtModel.setPT(companyCode)` and `MenuState.setCompanyName(companyCode)` (never raw `state.companyName = ...`), and unconditionally `await prefs.setString('CompanyName', companyCode)` on switch.
- **Keep Both Company Switchers in Sync**: Users can switch PTs from both `home_menu.dart` (Home Screen) and `collapsible_sidebar.dart` (`Tap to switch` modal dialog). Both flows must clear `state.userAccessList` before adding new access records, refresh `readCompanyAuthorization()`, and sync `MenuState` / `PtModel` / `SharedPreferences`.
- **Null-Safe Company Flags (`Spr` vs `SPr`)**: Always read company authorization booleans from `SharedPreferences` with `?? false` (never `!`), and handle both `'Spr'` and `'SPr'` keys consistently.

## External Web / Power BI Pages
- Full-page `HtmlElementView` / Power BI views under `lib/external_web/pages/` MUST include a themed `AppBar` (`AppColors.softCharcoal`, bottom `AppColors.border`) with a back button (`Icons.arrow_back_rounded`) navigating to `RoutesConstant.menu` and a clear page title.

## Provider & Flutter Web Release-Mode Safety
- **Never Notify Synchronously During Build/Mount**: Do NOT call `ChangeNotifier` methods that invoke `notifyListeners()` synchronously inside `initState()`, `build()`, or `dispose()`. In Flutter Web release builds (`flutter build web`), `assert`s are stripped, which can permanently stick root `_InheritedProviderScopeElement`s (`MenuState`, etc.) at `_dirty == true, _inDirtyList == false` — breaking all dynamic UI updates until a browser refresh while appearing to work in `flutter run` (debug mode).
- **Use `_SafeChangeNotifier`**: Root `ChangeNotifier` providers in `lib/core/providers/Provider.dart` (`MenuState`, `PtModel`, `UserIDmodel`, `LoadingModel`) MUST retain the `_SafeChangeNotifier` mixin so `notifyListeners()` is deferred via `WidgetsBinding.instance.addPostFrameCallback` whenever `SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks`.
- **Silent Reset + Post-Frame Load**: In page `initState()` (e.g., `absent_history.dart`, `browse_salesman.dart`), reset shared provider state with `notify: false` (e.g., `resetAbsentHistory(notify: false)`) and schedule initial async loads (e.g., `loadSipBranches()`) inside `WidgetsBinding.instance.addPostFrameCallback`.
- **Cascading Filter Reactivity**: For cascading SIP filter pages (`absent_history.dart`, `browse_salesman.dart`), avoid volatile `ValueKey`s on `DropdownButton` that change on item selection, and keep direct `MenuState` listener / `setState` updates around async filter fetches.

## Verification
- After any change to menu access rules, update and run:
  - `flutter test test/core/config/menu_access_policy_test.dart`
  - `flutter analyze` on all modified files.
- After fixing production-only web reactivity or `Provider` lifecycle issues, verify with `flutter build web`.
