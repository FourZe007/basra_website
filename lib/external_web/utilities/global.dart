import 'package:shared_preferences/shared_preferences.dart';

String linkBIDaily =
    'https://app.powerbi.com/view?r=eyJrIjoiMWNhNWIzZmMtZDdlOC00NjBmLWFhOTAtNGI3MWQ3YWZlNjE0IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9';
String linkBIEndMonth =
    'https://app.powerbi.com/view?r=eyJrIjoiYTUyNDZmYmQtZDc0My00ZDgxLWIwYjItMWM4NzE2ZGNiYTZhIiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9';
String linkBIProductivity =
    'https://app.powerbi.com/view?r=eyJrIjoiOWJkYTQ4MTYtZGU5Yy00N2ViLWJiZTEtNWVmYWZhZmE3ZjljIiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9';
String linkBIPSI =
    'https://app.powerbi.com/view?r=eyJrIjoiMWUzMTZiNWQtNjY5Yy00MTYzLWJhOGEtNjc1MjIzMmQwYjQ0IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9';
String linkBISummary =
    "https://app.powerbi.com/view?r=eyJrIjoiODBlMDEyMzYtZDYyMy00MmNjLTlmZWQtNTMzYjc4OTM4MjIwIiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9";

String linkBISalesProcess =
    'https://app.powerbi.com/view?r=eyJrIjoiZjBjZjQwYjQtMWRlZS00OTZhLTk5NTctMTNhNGZjNDhhYzA5IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9';

/// Access level (EntryLevelID / "Hak Akses") of the SPV AREA role.
/// SPV AREA users only see "Sales Process" in Dashboard Sales and no
/// "TARGET" segment in Operational Dealer.
Future<bool> isSpvArea() async {
  final prefs = await SharedPreferences.getInstance();
  final entryLevel = prefs.getString('EntryLevelID');

  // Menggunakan operator || (ATAU) dan membandingkan dengan teks (String)
  return entryLevel == '55' || entryLevel == '211';
}

String linkBIOperationalDealerReport =
    "https://docs.google.com/spreadsheets/d/1WFWO4ebAyF5VSNtzrw2YDduBlQ9FuMvfllRRE_i5keE/edit?usp=sharing";

String linkBIGoogleReview =
    "https://app.powerbi.com/view?r=eyJrIjoiZjI0NDlmMzUtYzQwNC00ZmE4LTgwZTItMWM1NjZkMzA5ZGE0IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9";

String linkBIOperationalSalesSupervisor =
    " https://docs.google.com/spreadsheets/d/17Qwh9yUak1mCQC_VgbgYX4N7_Qlav6ICsJb6OOleFZ0/edit?usp=sharing";

String linkBIManpowerCondition =
    "https://app.fabric.microsoft.com/view?r=eyJrIjoiZWQzZmEwMDUtMTkzYy00OGM0LWJkZWItYmY2YzZlZjc2Nzc4IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9";

String linkBINetworkReport =
    "https://app.powerbi.com/view?r=eyJrIjoiMDk5Zjk3ZmUtYjQ1OS00MTlkLThhNTgtN2ZkNWI4ZWNhZDY0IiwidCI6ImRmYzEwN2Q2LWUyNTgtNDIxZS1iMDU1LTVmYWIyOTA4NjlhMCJ9";

String linkBISparepartSTSJ =
    'https://app.powerbi.com/view?r=eyJrIjoiMTc5YTJhNDktOGVmMS00ZmRkLWI0YTctZDc0MzlkMmY3ZDIzIiwidCI6ImFkZTM4N2I3LTY5YjctNGJhNC05NTA2LWU3M2Y2YjI0MjMzNSJ9';

String linkBISparepartSAMP =
    'https://app.powerbi.com/view?r=eyJrIjoiY2M5ZGRlNDAtZTQ0MS00NTYzLTlhMTItOThjZTI1ZGEyODc2IiwidCI6ImFkZTM4N2I3LTY5YjctNGJhNC05NTA2LWU3M2Y2YjI0MjMzNSJ9';

String linkView1 = 'https://cobapowerbi.kopicast.web.id/';
String googleFormNetwork = "https://forms.gle/miYEM6v7TEX1BP729";
String spreadSheetNetwork =
    'https://docs.google.com/spreadsheets/d/1ZA42YNAe5Lch3Z_pRA6NbaW94CkQOxUPqTU3ug8NEF0/edit?usp=sharing';
String petunjukNetwork =
    'https://drive.google.com/drive/folders/1FR27TbJLEBz-psX-bYirwN1UkOH_XQbN';
