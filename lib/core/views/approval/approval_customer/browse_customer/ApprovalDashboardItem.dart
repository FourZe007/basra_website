class ApprovalItem {
  final String NomorNumerator;
  final String NamaToko;
  final String NamaOwner;
  final String NoPelanggan;
  final String NoTelepon;
  final String NPWP;
  final String StatusToko;
  String? FotoKTPBase64;
  String? FotoNPWPBase64;
  String? FotoTokoBase64;
  final String AlamatToko;
  final String AlamatRumah;
  final String StatusRumah;
  final double OmzetYGP;
  final double OmzetOil;
  final double TargetYGP;
  final double TargetOil;
  final double BasicDisc;
  final double LimitYGP;
  final double LimitOli;
  final String FootNotes;
  final int C_TOP;
  final String Status;
  final String StatusManagerArea;
  final String StatusFinance;
  final String StatusGM1;
  final String StatusGM2;
  final String StatusDirektur;

  final String TanggalDibuat;
  final String SubmitDate;
  final String StatusName;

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

  final String StatusDateA1;
  final String StatusDateA2;
  final String StatusDateA3;
  final String StatusDateA4;
  final String StatusDateA5;

  final int ApprovalLevel;
  final String UserIDPengajuan;

  final String ShopProvince;
  final String ShopDistrict;
  final String ShopSubDistrict;
  final String ShopVillage;
  final String ShopPostalCode;

  ApprovalItem({
    required this.NomorNumerator,
    required this.NamaToko,
    required this.NamaOwner,
    required this.NoPelanggan,
    required this.NoTelepon,
    required this.NPWP,
    required this.StatusToko,
    this.FotoKTPBase64,
    this.FotoNPWPBase64,
    this.FotoTokoBase64,
    required this.AlamatToko,
    required this.AlamatRumah,
    required this.StatusRumah,
    required this.OmzetYGP,
    required this.OmzetOil,
    required this.TargetYGP,
    required this.TargetOil,
    required this.BasicDisc,
    required this.LimitYGP,
    required this.LimitOli,
    required this.FootNotes,
    required this.C_TOP,
    required this.Status,
    required this.StatusManagerArea,
    required this.StatusFinance,
    required this.StatusGM1,
    required this.StatusGM2,
    required this.StatusDirektur,
    required this.TanggalDibuat,
    required this.SubmitDate,
    required this.StatusName,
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
    required this.UserIDPengajuan,
    required this.StatusDateA1,
    required this.StatusDateA2,
    required this.StatusDateA3,
    required this.StatusDateA4,
    required this.StatusDateA5,
    // shop section
    required this.ShopProvince,
    required this.ShopDistrict,
    required this.ShopSubDistrict,
    required this.ShopPostalCode,
    required this.ShopVillage,
    this.ApprovalLevel = 0,
  });
}
