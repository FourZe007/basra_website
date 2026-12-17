/// One row of the redeemed voucher list.
class RedeemedVoucher {
  const RedeemedVoucher({
    required this.memberId,
    required this.memberName,
    required this.phoneNo,
    required this.emailAddress,
    required this.transDate,
    required this.voucherNo,
    required this.voucherName,
    required this.expirationDate,
    required this.refNo,
    required this.voucherStatus,
  });

  final String memberId;
  final String memberName;
  final String phoneNo;
  final String emailAddress;
  final String transDate;
  final String voucherNo;
  final String voucherName;
  final String expirationDate;
  final String refNo;
  final String voucherStatus;

  /// [json] has lower-cased keys.
  factory RedeemedVoucher.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';

    return RedeemedVoucher(
      memberId: text('memberid'),
      memberName: text('membername'),
      phoneNo: text('phoneno'),
      emailAddress: text('emailaddress'),
      transDate: text('transdate'),
      voucherNo: text('voucherno'),
      voucherName: text('vouchername'),
      expirationDate: text('expirationdate'),
      refNo: text('refno'),
      voucherStatus: text('voucherstatus'),
    );
  }
}
