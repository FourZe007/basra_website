class ApprovalUpLimitItem {
  final String NomorNumerator;
  final String CustomerID;
  final String CName;

  final double CurrentBasicDisc;
  final double CurrentYGPLimit;
  final double CurrentOilLimit;

  final double NewBasicDisc;
  final double NewYGPLimit;
  final double NewOilLimit;

  final double TOmzet;
  final double AOmzet;

  final String Footnotes;
  final String UserID;
  final String SysDate;

  final String Status;
  final String StatusName;
  final String SubmitDate;

  final String StatusA1;

  final String StatusA2;

  final String StatusA3;

  final String StatusA4;

  final String StatusA5;

  final String A1UserID;
  final String A2UserID;
  final String A3UserID;
  final String A4UserID;
  final String A5UserID;

  final int FlagA1;
  final int FlagA2;
  final int FlagA3;
  final int FlagA4;
  final int FlagA5;

  final int ApprovalLevel;

  final String StatusDateA1;
  final String StatusDateA2;
  final String StatusDateA3;
  final String StatusDateA4;
  final String StatusDateA5;

  final List<DetailOmzet> Detail;

  ApprovalUpLimitItem({
    required this.NomorNumerator,
    required this.CustomerID,
    required this.CName,
    required this.CurrentBasicDisc,
    required this.CurrentYGPLimit,
    required this.CurrentOilLimit,
    required this.NewBasicDisc,
    required this.NewYGPLimit,
    required this.NewOilLimit,
    required this.TOmzet,
    required this.AOmzet,
    required this.Footnotes,
    required this.UserID,
    required this.SysDate,
    required this.Status,
    required this.StatusName,
    required this.SubmitDate,
    required this.StatusA1,
    required this.StatusA2,
    required this.StatusA3,
    required this.StatusA4,
    required this.StatusA5,
    required this.A1UserID,
    required this.A2UserID,
    required this.A3UserID,
    required this.A4UserID,
    required this.A5UserID,
    required this.FlagA1,
    required this.FlagA2,
    required this.FlagA3,
    required this.FlagA4,
    required this.FlagA5,
    required this.Detail,
    required this.StatusDateA1,
    required this.StatusDateA2,
    required this.StatusDateA3,
    required this.StatusDateA4,
    required this.StatusDateA5,
    this.ApprovalLevel = 0,
  });
}

class DetailOmzet {
  final String Bulan;
  final String NamaBulan;
  final double Omzet;
  final double Retur;

  DetailOmzet({
    required this.Bulan,
    required this.NamaBulan,
    required this.Omzet,
    required this.Retur,
  });
}

class CustomerInformation {
  String NamaCustomer;
  String KodeCustomer;
  String AlamatCustomer;
  String NoNPWP;
  String NoHpCustomer;

  CustomerInformation(
      {required this.NamaCustomer, required this.KodeCustomer, required this.AlamatCustomer, required this.NoNPWP, required this.NoHpCustomer});
}
