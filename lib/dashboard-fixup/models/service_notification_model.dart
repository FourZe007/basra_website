/// One row of the reminder service or satisfaction survey notification list.
/// Both endpoints return the same fields.
class ServiceNotification {
  const ServiceNotification({
    required this.memberId,
    required this.memberName,
    required this.phoneNo,
    required this.emailAddress,
    required this.sysDate,
    required this.bsName,
    required this.transDate,
    required this.unitId,
    required this.plateNo,
  });

  final String memberId;
  final String memberName;
  final String phoneNo;
  final String emailAddress;
  final String sysDate;
  final String bsName;
  final String transDate;
  final String unitId;
  final String plateNo;

  /// [json] has lower-cased keys.
  factory ServiceNotification.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';

    return ServiceNotification(
      memberId: text('memberid'),
      memberName: text('membername'),
      phoneNo: text('phoneno'),
      emailAddress: text('emailaddress'),
      sysDate: text('sysdate'),
      bsName: text('bsname'),
      transDate: text('transdate'),
      unitId: text('unitid'),
      plateNo: text('plateno'),
    );
  }
}
