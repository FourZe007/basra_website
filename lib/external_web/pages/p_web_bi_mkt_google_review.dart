import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:stsj/external_web/utilities/global.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/router/router_const.dart';
import 'package:web/web.dart' as web;

class PWebBIMktGoogleReview extends StatefulWidget {
  const PWebBIMktGoogleReview({super.key});

  @override
  State<PWebBIMktGoogleReview> createState() => _MyPageState();
}

class _MyPageState extends State<PWebBIMktGoogleReview> {
  String currentURL = '';
  final String viewID = "googlereview-iframe";

  void _registerViewFactory(String url) {
    ui.platformViewRegistry.registerViewFactory(viewID, (int viewId) {
      final element = web.HTMLIFrameElement()
        ..src = url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = 'calc(100% + 30px)';
      return element;
    });
  }

  @override
  void initState() {
    super.initState();
    currentURL = linkBIGoogleReview;
    _registerViewFactory(currentURL);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        backgroundColor: AppColors.softCharcoal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1.0),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          tooltip: 'Kembali ke Menu',
          onPressed: () => context.goNamed(RoutesConstant.menu),
        ),
        title: const Text(
          'Dashboard Google Review',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: HtmlElementView(key: ValueKey(currentURL), viewType: viewID),
    );
  }
}
