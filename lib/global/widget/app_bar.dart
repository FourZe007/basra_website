import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stsj/core/config/menu_access_policy.dart';
import 'package:stsj/core/controller/Login_controller.dart';
import 'package:stsj/core/models/AuthModel/Auth_Model.dart';
import 'package:stsj/core/providers/Provider.dart';
import 'package:stsj/global/globalVar.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/core/views/app_shell.dart';

import 'package:stsj/router/router_const.dart';
import 'package:stsj/static/screenConstant.dart';

class CustomAppBar extends StatefulWidget {
  const CustomAppBar({
    Key? key,
    this.goBack,
    this.isRoutes = true,
    this.imageSize = 50,
    this.onHamburgerTap,
    this.title,
  }) : super(key: key);

  final String? goBack;
  final bool isRoutes;
  final double imageSize;

  /// Replaces the Basra logo. A page that shows its own logo and name here
  /// (for example the FixUp Moto pages) does not need the Basra logo as well.
  /// It is aligned to the start, next to the back button, instead of centered.
  /// Without it every page keeps the centered Basra logo.
  final Widget? title;

  /// When provided, a hamburger icon button is shown in the leading area
  /// instead of the back arrow. Used by [MenuPages] on narrow screens to
  /// open the sidebar drawer.
  final VoidCallback? onHamburgerTap;

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  void initState() {
    super.initState();
  }

  Widget _buildBasraLogo() {
    return Image.asset(
      'assets/images/stsj.png',
      width: widget.imageSize,
    );
  }

  /// Username and app version pill. Tapping it opens the account menu.
  Widget _buildUserActions({required VoidCallback onLogout}) {
    final pillRadius = BorderRadius.circular(AppRadii.full);

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Center(
        child: PopupMenuButton<String>(
          tooltip: 'Account',
          position: PopupMenuPosition.under,
          borderRadius: pillRadius,
          color: AppColors.softCharcoal,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
            side: const BorderSide(color: AppColors.border),
          ),
          onSelected: (value) {
            if (value == 'logout') {
              onLogout();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: const [
                  Icon(Icons.logout_rounded,
                      size: 16, color: AppColors.accentCoral),
                  SizedBox(width: 8),
                  Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.accentCoral,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          // Ink (not Container) so the hover/tap highlight paints over the pill.
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.darkGrey,
              borderRadius: pillRadius,
              border: Border.all(color: AppColors.border, width: 1.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  GlobalVar.username,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accentYellow.withValues(alpha: 0.15),
                    borderRadius: pillRadius,
                  ),
                  child: const Text(
                    'v2.1.0',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentYellow,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? router;
    if (widget.isRoutes) {
      try {
        router = GoRouterState.of(context).name;
      } catch (_) {
        router = null;
      }
    }
    final state = Provider.of<MenuState>(context);
    print('CustomAppbar Current route: $router');

    double screenWidth = MediaQuery.of(context).size.width;
    bool screen = screenWidth >= kMobileBreakpoint;

    if (widget.isRoutes) {
      final canGoBack = router != RoutesConstant.homepage &&
          router != RoutesConstant.report &&
          widget.goBack != null;

      return AppBar(
        centerTitle: widget.title == null,
        backgroundColor: AppColors.softCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1.0),
        ),
        toolbarHeight: 56,
        leading: (!screen)
            ? Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.darkGrey,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.border, width: 1.0),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.menu_rounded,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    if (widget.onHamburgerTap != null) {
                      widget.onHamburgerTap!();
                    } else {
                      appShellScaffoldKey.currentState?.openDrawer();
                    }
                  },
                  tooltip: 'Menu',
                ),
              )
            : canGoBack
                ? BackButton(
                    onPressed: () {
                      if (router == RoutesConstant.absentHistory) {
                        state.resetAbsentHistory();
                      }

                      if (widget.goBack == RoutesConstant.menu) {
                        final infoRoutes = [
                          RoutesConstant.report,
                          RoutesConstant.absentHistory,
                          RoutesConstant.browseSalesman,
                          RoutesConstant.bikesHistory,
                          RoutesConstant.serviceHistory,
                          RoutesConstant.mdsSparepartStock,
                        ];

                        final toolRoutes = [
                          RoutesConstant.service,
                          RoutesConstant.branchFreeStock,
                          RoutesConstant.importAlokasiBM,
                          RoutesConstant.koreksiAlokasiBM,
                          RoutesConstant.importCetakQR,
                        ];

                        if (MenuAccessPolicy.isBookingOnlyLevel(
                            state.getEntryLevelId)) {
                          state.setStaticMenuNotifier('dashboard');
                        } else if (infoRoutes.contains(router)) {
                          state.setStaticMenuNotifier('report');
                        } else if (toolRoutes.contains(router)) {
                          state.setStaticMenuNotifier('tools');
                        }
                      }

                      context.goNamed(widget.goBack!);
                    },
                  )
                : null,
        title: widget.title ?? _buildBasraLogo(),
        actions: [
          _buildUserActions(
            onLogout: () async {
              await Auth.resetAuth();
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              await prefs.clear();

              if (context.mounted) context.go(RoutesConstant.login);

              Fluttertoast.showToast(
                msg: 'Logout berhasil!',
                textColor: Colors.black,
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.CENTER,
                webPosition: 'center',
                webBgColor: 'linear-gradient(to right, #00FF00, #00FF00)',
                timeInSecForIosWeb: 2,
              );
            },
          ),
        ],
      );
    } else {
      return AppBar(
        centerTitle: widget.title == null,
        backgroundColor: AppColors.raisinBlack,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1.0),
        ),
        toolbarHeight: 56,
        leading: BackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: widget.title ?? _buildBasraLogo(),
        actions: [
          _buildUserActions(
            onLogout: () {
              DataLoginController.removeDataUser();
              context.go(RoutesConstant.login);

              Fluttertoast.showToast(
                msg: "Anda telah Logout",
                toastLength: Toast.LENGTH_LONG,
                gravity: ToastGravity.CENTER,
                webPosition: "center",
                webBgColor: "linear-gradient(to right, #00FF00, #00FF00)",
                timeInSecForIosWeb: 2,
              );
            },
          ),
        ],
      );
    }
  }
}
