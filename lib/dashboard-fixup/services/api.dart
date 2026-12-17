import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:stsj/dashboard-fixup/models/dashboard1_model.dart';
import 'package:stsj/dashboard-fixup/models/dashboard2_model.dart';
import 'package:stsj/dashboard-fixup/models/dashboard3_model.dart';
import 'package:stsj/dashboard-fixup/models/dashboard4_model.dart';
import 'package:stsj/dashboard-fixup/models/dashboard5_model.dart';
import 'package:stsj/dashboard-fixup/models/parameter_model.dart';
import 'package:stsj/dashboard-fixup/models/redeemed_voucher_model.dart';
import 'package:stsj/dashboard-fixup/models/service_notification_model.dart';

class SampApi {
  /// POSTs to a DBFUMoto browse endpoint and returns its data rows. Keys are
  /// lower-cased, so `Code`/`code` and `MemberID`/`memberID` read the same.
  static Future<List<Map<String, dynamic>>> _browse(
      String endpoint, Map<String, String> body) async {
    var url =
        Uri.https('wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/$endpoint');
    try {
      final respon = await http.post(
        url,
        body: jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode != 200) {
        throw ('${respon.statusCode} : ${respon.reasonPhrase}');
      }

      final result = _lowerCaseKeys(json.decode(respon.body));
      if (result['code'] != '100') {
        throw (result['msg'] ?? 'DATA NOT FOUND');
      }

      return [
        for (final row in (result['data'] as List?) ?? const [])
          _lowerCaseKeys(row)
      ];
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Map<String, dynamic> _lowerCaseKeys(dynamic map) => {
        for (final entry in (map as Map<String, dynamic>).entries)
          entry.key.toLowerCase(): entry.value,
      };

  static Future<List<ServiceNotification>> getReminderServiceNotifications(
      String beginDate, String endDate) async {
    final rows = await _browse('BrowseReminderServiceNotification',
        {'BeginDate': beginDate, 'EndDate': endDate});
    return rows.map(ServiceNotification.fromJson).toList();
  }

  static Future<List<ServiceNotification>> getSurveyKepuasanNotifications(
      String beginDate, String endDate) async {
    final rows = await _browse('BrowseSurveyKepuasanNotification',
        {'BeginDate': beginDate, 'EndDate': endDate});
    return rows.map(ServiceNotification.fromJson).toList();
  }

  /// [status] is VALID, EXPIRED or USED, or '' for all of them.
  static Future<List<RedeemedVoucher>> getRedeemedVouchers(
      String beginDate, String endDate, String status) async {
    final rows = await _browse('BrowseRedeemedVoucher', {
      'BeginDate': beginDate,
      'EndDate': endDate,
      'VoucherStatus': status,
    });
    return rows.map(RedeemedVoucher.fromJson).toList();
  }

  /// Names of every FixUp Moto workshop, sorted, from the shared master list
  /// (`/apiSAMP/Master` with `Jenis: BRANCHSHOP`). The list does not depend on
  /// any search. Only the name is read, so an odd coordinate in a record
  /// cannot fail it.
  static Future<List<String>> getWorkshopNames() async {
    var url = Uri.https('wsip.yamaha-jatim.co.id:2448', '/apiSAMP/Master');
    try {
      final respon = await http.post(
        url,
        body: jsonEncode({'Jenis': 'BRANCHSHOP'}),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 60));

      if (respon.statusCode != 200) {
        throw ('${respon.statusCode} : ${respon.reasonPhrase}');
      }

      // The body is a JSON object, or on some responses a JSON string that
      // holds one.
      dynamic body = json.decode(respon.body);
      if (body is String) body = json.decode(body);

      // Errors answer HTTP 200 with a Code other than 100.
      final result = _lowerCaseKeys(body);
      if (result['code'] != '100') {
        throw (result['msg'] ?? 'DATA NOT FOUND');
      }

      final names = {
        for (final row in (result['data'] as List?) ?? const [])
          if (_lowerCaseKeys(row)['bsname']?.toString().trim().isNotEmpty ??
              false)
            _lowerCaseKeys(row)['bsname'].toString().trim(),
      }.toList()
        ..sort();
      return names;
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<List<Dashboard1>> getDashboard1(
      String user, String bulan, String tahun) async {
    var url = Uri.https(
        'wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/Dashboard01');
    http.Response respon;
    try {
      respon = await http.post(
        url,
        body: jsonEncode({'UserID': user, 'Bulan': bulan, 'Tahun': tahun}),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100') {
          List<Dashboard1> list = (jsonDecode['data'] as List)
              .map<Dashboard1>((data) => Dashboard1.fromJson(data))
              .toList();

          return list;
        } else {
          throw (jsonDecode['msg'] ?? 'DATA NOT FOUND');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<List<Dashboard2>> getDashboard2(
      String user, String branchshop, String periode) async {
    var url = Uri.https(
        'wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/DashboardFUDaily');
    http.Response respon;
    try {
      respon = await http.post(
        url,
        body: jsonEncode({
          'UserID': user,
          'Branch': branchshop == '' ? '' : branchshop.substring(0, 2),
          'Shop': branchshop == '' ? '' : branchshop.substring(2, 4),
          'Periode': periode,
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100') {
          List<Dashboard2> list = (jsonDecode['data'] as List)
              .map<Dashboard2>((data) => Dashboard2.fromJson(data))
              .toList();

          return list;
        } else {
          throw (jsonDecode['msg'] ?? 'DATA NOT FOUND');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<List<Dashboard3>> getDashboard3(
      String user, String branchshop, String periode) async {
    var url = Uri.https('wsip.yamaha-jatim.co.id:2448',
        '/DBapi/DBFUMoto/DashboardFUDailyMekanik');
    http.Response respon;
    try {
      respon = await http.post(
        url,
        body: jsonEncode({
          'UserID': user,
          'Branch': branchshop == '' ? '' : branchshop.substring(0, 2),
          'Shop': branchshop == '' ? '' : branchshop.substring(2, 4),
          'Periode': periode,
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100') {
          List<Dashboard3> list = (jsonDecode['data'] as List)
              .map<Dashboard3>((data) => Dashboard3.fromJson(data))
              .toList();

          return list;
        } else {
          throw (jsonDecode['msg'] ?? 'DATA NOT FOUND');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<List<Dashboard4>> getDashboard4(
      String user, String branchshop, String periode) async {
    var url = Uri.https(
        'wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/DashboardFUMonthly');
    http.Response respon;
    try {
      respon = await http.post(
        url,
        body: jsonEncode({
          'UserID': user,
          'Branch': branchshop == '' ? '' : branchshop.substring(0, 2),
          'Shop': branchshop == '' ? '' : branchshop.substring(2, 4),
          'Periode': periode,
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100') {
          List<Dashboard4> list = (jsonDecode['data'] as List)
              .map<Dashboard4>((data) => Dashboard4.fromJson(data))
              .toList();

          return list;
        } else {
          throw (jsonDecode['msg'] ?? 'DATA NOT FOUND');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<List<Dashboard5>> getDashboard5(
      String id, String nama, String hp) async {
    var url = Uri.https(
        'wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/BrowseMembership');
    http.Response respon;
    try {
      respon = await http.post(
        url,
        body: jsonEncode({
          'MemberID': id,
          'MemberName': nama,
          'PhoneNo': hp,
          'BranchShop': '',
          'BeginDate': '',
          'EndDate': '',
          'TotalVisit1': 0,
          'TotalVisit2': 0,
          'TotalAmount1': 0,
          'TotalAmount2': 0,
        }),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));

      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100') {
          List<Dashboard5> list = (jsonDecode['data'] as List)
              .map<Dashboard5>((data) => Dashboard5.fromJson(data))
              .toList();

          return list;
        } else {
          throw (jsonDecode['msg'] ?? 'DATA NOT FOUND');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }

  static Future<Map<String, dynamic>> prosesUploadExcel(
      List<Parameter> listData) async {
    var url = Uri.https(
        'wsip.yamaha-jatim.co.id:2448', '/DBapi/DBFUMoto/ModifyFUDailyTarget');
    dynamic respon;
    List<Map<String, dynamic>> tmp = [
      for (Parameter data in listData)
        Map.of({
          "Branch": data.branch,
          "Shop": data.shop,
          "TransDate": data.tanggal,
          "SA": data.sa,
          "Teknisi": data.mekanik,
          "HariKerja": data.hariKerja,
          "RUT": data.rut,
        })
    ];
    try {
      respon = await http.post(
        url,
        body: jsonEncode(tmp),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
      ).timeout(const Duration(seconds: 180));
      if (respon.statusCode == 200) {
        var jsonDecode = json.decode(respon.body);
        if (jsonDecode['code'] == '100' &&
            jsonDecode['data'][0]['resultMessage'] == 'Sukses') {
          return jsonDecode['data'][0];
        } else {
          throw (jsonDecode['msg'] ?? 'UPLOAD GAGAL');
        }
      } else {
        throw ('${respon.statusCode.toString()} : ${respon.reasonPhrase.toString()}');
      }
    } on TimeoutException {
      throw ('TIME OUT');
    } catch (e) {
      throw (e.toString());
    }
  }
}
