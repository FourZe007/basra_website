import 'package:flutter/material.dart';
import 'package:stsj/core/cleanArc/dashboard_service/widgets/dropdown_custom.dart';
import 'package:stsj/dashboard-fixup/utilities/utils.dart';

/// How many years before the current one the filter offers.
const int _yearsBack = 4;

/// Button showing the selected month and year. Tapping it opens the picker.
class PeriodFilterButton extends StatelessWidget {
  const PeriodFilterButton({
    super.key,
    required this.period,
    required this.onChanged,
  });

  /// The selected month, as its first day.
  final DateTime period;

  /// Called with a newly picked month. Null disables the button.
  final ValueChanged<DateTime>? onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) => _PeriodDialog(period),
    );
    if (picked != null && picked != period) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final month = listBulan[period.month - 1];

    return OutlinedButton(
      onPressed: onChanged == null ? null : () => _pick(context),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 24),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_month_outlined, size: 14),
          const SizedBox(width: 6),
          Text(
            '${month[0]}${month.substring(1).toLowerCase()} ${period.year}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const Icon(Icons.arrow_drop_down, size: 16),
        ],
      ),
    );
  }
}

class _PeriodDialog extends StatefulWidget {
  const _PeriodDialog(this.initial);

  final DateTime initial;

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  final DateTime now = DateTime.now();
  late int month = widget.initial.month;
  late int year = widget.initial.year;

  /// Months that have not started yet are not offered.
  int get lastMonth => year == now.year ? now.month : 12;

  void setMonth(String value) => setState(() => month = int.parse(value));

  void setYear(String value) => setState(() {
        year = int.parse(value);
        if (month > lastMonth) month = lastMonth;
      });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.bold);

    return Theme(
      data: ThemeData(),
      child: AlertDialog(
        title: const Text('FILTER',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bulan :', style: labelStyle),
              const SizedBox(height: 4),
              DropdownCustom(
                [
                  for (var m = 1; m <= lastMonth; m++)
                    {'id': '$m', 'text': listBulan[m - 1]},
                ],
                '$month',
                'Pilih Bulan',
                setMonth,
              ),
              const SizedBox(height: 12),
              const Text('Tahun :', style: labelStyle),
              const SizedBox(height: 4),
              DropdownCustom(
                [
                  for (var y = now.year; y >= now.year - _yearsBack; y--)
                    {'id': '$y', 'text': '$y'},
                ],
                '$year',
                'Pilih Tahun',
                setYear,
              ),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context, DateTime(year, month)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'CARI',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
