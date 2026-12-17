import 'package:flutter/material.dart';
import 'package:stsj/core/cleanArc/dashboard_service/helpers/format.dart';
import 'package:stsj/global/theme/app_theme.dart';

/// A date input in the Booking Service look that may stay empty.
///
/// Booking Service's own `CustomDatetimePicker` fills an empty date with today,
/// but the FPM lists treat an empty date as "no limit". This field shows
/// [hint] while [value] is '' and offers a clear button once a date is picked.
///
/// [value] and the callback use `yyyy-MM-dd`, or '' for none. The parent owns
/// the value, so resetting it needs no extra work.
class FpmDateField extends StatelessWidget {
  const FpmDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.hint = 'Pilih tanggal',
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(value) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryRed,
              onPrimary: Colors.white,
              surface: AppColors.mutedSurface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) onChanged(picked.toString().substring(0, 10));
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.md),
      onTap: enabled ? () => _pick(context) : null,
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 12, right: 4),
        decoration: BoxDecoration(
          color: AppColors.darkGrey,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: AppColors.border, width: 1.0),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: AppColors.primaryRed,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hasValue ? Format.tanggalFormat(value) : hint,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: hasValue ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (hasValue && enabled)
              IconButton(
                onPressed: () => onChanged(''),
                tooltip: 'Hapus tanggal',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
