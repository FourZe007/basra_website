import 'package:flutter/material.dart';
import 'package:stsj/ganti-koordinat/pages/koordinat_list.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/global/widget/app_bar.dart';
import 'package:stsj/router/router_const.dart';

/// Temporary menu name. `MenuAccessPolicy.canViewGantiKoordinat` decides who
/// can open it.
class GantiKoordinatPage extends StatelessWidget {
  const GantiKoordinatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: CustomAppBar(
          goBack: RoutesConstant.menu,
          title: const Text('Ganti Koordinat'),
        ),
      ),
      body: const KoordinatList(),
    );
  }
}
