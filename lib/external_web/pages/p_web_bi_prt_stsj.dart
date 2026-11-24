import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:stsj/external_web/utilities/global.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/router/router_const.dart';
import 'dart:ui_web' as ui;
import 'package:web/web.dart' as web;

class PWebBIPartSTSJ extends StatefulWidget {
  const PWebBIPartSTSJ({super.key});

  @override
  State<PWebBIPartSTSJ> createState() => _MyPageState();
}

class _MyPageState extends State<PWebBIPartSTSJ> {
  String currentURL = '';
  final String viewID = "part-stsj-iframe";

  void reloadPage(String url) {
    setState(() {
      ui.platformViewRegistry.registerViewFactory(viewID, (int viewId) {
        final element = web.HTMLIFrameElement()
          ..src = url
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = 'calc(100% + 30px)';
        return element;
      });
    });
  }

  @override
  void initState() {
    currentURL = linkBISparepartSTSJ;
    reloadPage(currentURL);
    super.initState();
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
          'Dashboard Sparepart STSJ',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: HtmlElementView(key: UniqueKey(), viewType: viewID),
    );
  }
}
