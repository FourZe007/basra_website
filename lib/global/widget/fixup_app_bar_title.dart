import 'package:flutter/material.dart';
import 'package:stsj/global/theme/app_theme.dart';

/// The FixUp Moto logo with a page title, for the `title` of [CustomAppBar].
///
/// The FixUp Moto pages show this instead of the Basra logo, so they do not
/// need a header row of their own under the bar.
///
/// On a phone the menu button and the username pill leave only about
/// 110-165 px for the title. With the logo it would be cut to "Rede…", so
/// below [logoMinWidth] the logo is left out and the title gets the room;
/// the [subtitle] below it still names the section.
class FixUpAppBarTitle extends StatelessWidget {
  const FixUpAppBarTitle({
    super.key,
    required this.title,
    this.subtitle = 'FixUP Moto',
    this.icon = Icons.two_wheeler_rounded,
  });

  final String title;
  final String subtitle;

  /// Drawn in place of the logo if the logo image cannot be loaded.
  final IconData icon;

  /// Room the app bar must give the title to also show the logo.
  static const double logoMinWidth = 200;

  static const double _logoSize = 36;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showLogo = constraints.maxWidth >= logoMinWidth;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLogo) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: Image.asset(
                  'assets/images/FixUp-Logo.png',
                  width: _logoSize,
                  height: _logoSize,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: _logoSize,
                    height: _logoSize,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryMaroon,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(icon, color: AppColors.primaryRed, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: showLogo ? 16 : 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
