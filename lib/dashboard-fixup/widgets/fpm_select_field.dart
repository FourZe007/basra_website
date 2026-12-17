import 'package:flutter/material.dart';
import 'package:stsj/global/theme/app_theme.dart';

/// A dropdown in the Booking Service look (the same box as its `StatusAsset`),
/// for any list of text [options].
class FpmSelectField extends StatelessWidget {
  const FpmSelectField({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.darkGrey,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          isDense: true,
          dropdownColor: AppColors.mutedSurface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: AppColors.primaryRed,
          ),
          value: options.contains(value) ? value : null,
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Text(
                  option,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
          onChanged: enabled
              ? (selected) {
                  if (selected != null && selected != value) {
                    onChanged(selected);
                  }
                }
              : null,
        ),
      ),
    );
  }
}
