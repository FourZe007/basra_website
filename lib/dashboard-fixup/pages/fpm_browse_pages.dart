// The live FPM list pages. Each needs its own widget class, so that moving
// between two of them never reuses the other's rows.
import 'package:flutter/material.dart';
import 'package:stsj/core/cleanArc/dashboard_service/helpers/format.dart';
import 'package:stsj/dashboard-fixup/models/redeemed_voucher_model.dart';
import 'package:stsj/dashboard-fixup/models/service_notification_model.dart';
import 'package:stsj/dashboard-fixup/pages/fpm_browse_page.dart';
import 'package:stsj/dashboard-fixup/services/api.dart';
import 'package:stsj/global/theme/app_theme.dart';

const List<String> _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// `2026-04-22` as `22 Apr 2026`. Anything that is not a date is left as it is.
String _readableDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value.isEmpty ? '-' : value;
  return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
}

/// The workshop, with the date of the transaction there under it.
Widget _workshopAndDate(ServiceNotification row) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        row.bsName.isEmpty ? '-' : row.bsName,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 4),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.event_outlined,
            size: 13,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              _readableDate(row.transDate),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Columns shared by the reminder service and satisfaction survey lists.
@visibleForTesting
final List<BrowseColumn<ServiceNotification>> notificationColumns = [
  BrowseColumn('MEMBER ID', (row) => row.memberId, flex: 1.2),
  BrowseColumn('NAMA', (row) => row.memberName, flex: 1.3),
  BrowseColumn('TELEPON', (row) => Format.phoneFormat(row.phoneNo)),
  BrowseColumn('EMAIL', (row) => row.emailAddress, flex: 1.2),
  BrowseColumn(
    'BENGKEL / TGL TRANSAKSI',
    (row) => '${row.bsName}\n${_readableDate(row.transDate)}',
    flex: 1.8,
    cell: _workshopAndDate,
  ),
  BrowseColumn('UNIT', (row) => row.unitId, flex: 1.1),
  BrowseColumn('NO. POLISI', (row) => row.plateNo),
];

/// Summary cards shared by the reminder service and satisfaction survey lists.
@visibleForTesting
final List<BrowseSummary<ServiceNotification>> notificationSummaries = [
  BrowseSummary(
    'Member Unik',
    Icons.groups_rounded,
    (rows) => rows.map((row) => row.memberId).toSet().length,
    color: AppColors.accentPurple,
    background: const Color(0xFFEDE9FE),
  ),
  BrowseSummary(
    'Bengkel',
    Icons.storefront_outlined,
    (rows) => rows.map((row) => row.bsName).toSet().length,
    color: AppColors.accentGreen,
    background: const Color(0xFFDCFCE7),
  ),
];

/// What the search box looks in. The fields are joined by a line break, which
/// cannot be typed, so a search never matches across two fields. The phone is
/// searched as it is shown (+62...).
String _joinSearchFields(List<String> fields) => fields.join('\n');

String _notificationSearchText(ServiceNotification row) => _joinSearchFields([
      row.memberId,
      row.memberName,
      Format.phoneFormat(row.phoneNo),
      row.emailAddress,
      row.unitId,
      row.plateNo,
    ]);

String _voucherSearchText(RedeemedVoucher row) => _joinSearchFields([
      row.memberId,
      row.memberName,
      Format.phoneFormat(row.phoneNo),
      row.emailAddress,
      row.voucherNo,
      row.voucherName,
      row.refNo,
    ]);

/// Dropdown of all workshops (the master list), not just the ones in the
/// loaded rows.
final BrowseOption<ServiceNotification> _workshopOption = BrowseOption(
  'BENGKEL',
  (row) => row.bsName,
  loadChoices: SampApi.getWorkshopNames,
);

/// Voucher states, with the colors of the Booking Service status badges.
const String _valid = 'VALID';
const String _used = 'USED';
const String _expired = 'EXPIRED';

Widget _voucherStatusBadge(String status) {
  final Color background;
  final Color color;
  final IconData icon;

  switch (status.toUpperCase()) {
    case _valid:
      background = const Color(0xFFDCFCE7);
      color = AppColors.accentGreen;
      icon = Icons.check_circle_rounded;
    case _expired:
      background = const Color(0xFFFFE4E6);
      color = AppColors.accentCoral;
      icon = Icons.cancel_rounded;
    default:
      background = const Color(0xFFFEF3C7);
      color = const Color(0xFFD97706);
      icon = Icons.schedule_rounded;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            status.isEmpty ? '-' : status,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

@visibleForTesting
final List<BrowseColumn<RedeemedVoucher>> voucherColumns = [
  BrowseColumn('MEMBER ID', (row) => row.memberId, flex: 1.2),
  BrowseColumn('NAMA', (row) => row.memberName, flex: 1.3),
  BrowseColumn('TELEPON', (row) => Format.phoneFormat(row.phoneNo)),
  BrowseColumn('EMAIL', (row) => row.emailAddress, flex: 1.2),
  BrowseColumn('TGL TRANSAKSI', (row) => Format.tanggalFormat(row.transDate)),
  BrowseColumn('NO. VOUCHER', (row) => row.voucherNo, flex: 1.4),
  BrowseColumn('NAMA VOUCHER', (row) => row.voucherName, flex: 1.8),
  BrowseColumn(
      'BERLAKU S/D', (row) => Format.tanggalFormat(row.expirationDate)),
  BrowseColumn('REF NO', (row) => row.refNo),
  BrowseColumn(
    'STATUS',
    (row) => row.voucherStatus,
    flex: 0.9,
    cell: (row) => _voucherStatusBadge(row.voucherStatus),
  ),
];

BrowseSummary<RedeemedVoucher> _voucherSummary(
  String title,
  String status,
  IconData icon,
  Color color,
  Color background,
) {
  return BrowseSummary(
    title,
    icon,
    (rows) =>
        rows.where((row) => row.voucherStatus.toUpperCase() == status).length,
    color: color,
    background: background,
  );
}

@visibleForTesting
final List<BrowseSummary<RedeemedVoucher>> voucherSummaries = [
  _voucherSummary('Valid', _valid, Icons.verified_rounded,
      AppColors.accentGreen, const Color(0xFFDCFCE7)),
  _voucherSummary('Used', _used, Icons.schedule_rounded,
      const Color(0xFFD97706), const Color(0xFFFEF3C7)),
  _voucherSummary('Expired', _expired, Icons.cancel_outlined,
      AppColors.accentCoral, const Color(0xFFFFE4E6)),
];

class ReminderServicePage extends StatelessWidget {
  const ReminderServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FpmBrowsePage<ServiceNotification>(
      title: 'Reminder Service',
      icon: Icons.notifications_active_outlined,
      columns: notificationColumns,
      summaries: notificationSummaries,
      searchText: _notificationSearchText,
      searchHint: 'ID, nama, telepon, email, unit, atau no. polisi',
      option: _workshopOption,
      fetch: (beginDate, endDate, _) =>
          SampApi.getReminderServiceNotifications(beginDate, endDate),
    );
  }
}

class SurveyKepuasanPage extends StatelessWidget {
  const SurveyKepuasanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FpmBrowsePage<ServiceNotification>(
      title: 'Survey Kepuasan',
      icon: Icons.sentiment_satisfied_alt_outlined,
      columns: notificationColumns,
      summaries: notificationSummaries,
      searchText: _notificationSearchText,
      searchHint: 'ID, nama, telepon, email, unit, atau no. polisi',
      option: _workshopOption,
      fetch: (beginDate, endDate, _) =>
          SampApi.getSurveyKepuasanNotifications(beginDate, endDate),
    );
  }
}

class RedeemedVoucherPage extends StatelessWidget {
  const RedeemedVoucherPage({super.key});

  static const String _allStatuses = 'SEMUA';

  @override
  Widget build(BuildContext context) {
    return FpmBrowsePage<RedeemedVoucher>(
      title: 'Redeemed Voucher',
      icon: Icons.confirmation_number_outlined,
      columns: voucherColumns,
      summaries: voucherSummaries,
      searchText: _voucherSearchText,
      searchHint: 'ID, nama, telepon, email, no. voucher, atau nama voucher',
      // SEMUA first, so it is the one preselected.
      statuses: const [_allStatuses, _valid, _expired, _used],
      fetch: (beginDate, endDate, status) => SampApi.getRedeemedVouchers(
          beginDate, endDate, status == _allStatuses ? '' : status),
    );
  }
}
