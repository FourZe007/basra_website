import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:stsj/ganti-koordinat/models/koordinat.dart';

/// Data source for Ganti Koordinat, which exists for STSJ only.
class KoordinatService {
  const KoordinatService({this.client});

  /// Replaced in tests.
  final http.Client? client;

  static const String _host = 'wsip.yamaha-jatim.co.id:2448';

  /// The store with [customerId], or null when the server has no data for it.
  Future<Koordinat?> fetch(String customerId) async {
    final stores = parse(await _post('/SIS/Customer/BrowseCoordinate', {
      'CompanyID': 'STSJ',
      'CustomerID': customerId,
    }));
    return stores.isEmpty ? null : stores.first;
  }

  /// Sends the coordinate of [koordinat], then reads the store back and returns
  /// it as the server now has it.
  ///
  /// Throws [UnverifiedSaveException] when the request was accepted but the
  /// read-back does not show the new coordinate.
  Future<Koordinat> save(Koordinat koordinat) async {
    final response = await _post('/SIS/Customer/ModifyCoordinate', {
      'CompanyID': 'STSJ',
      'CustomerID': koordinat.id,
      'Lat': koordinat.latitude,
      'Lng': koordinat.longitude,
    });
    if (response['Code'] != '100') {
      throw Exception('${response['Code']}: ${response['Msg']}');
    }

    bool same(double? a, double? b) =>
        a != null && b != null && (a - b).abs() < 0.000001;

    try {
      final stored = await fetch(koordinat.id);
      if (stored != null &&
          same(stored.latitude, koordinat.latitude) &&
          same(stored.longitude, koordinat.longitude)) {
        return stored;
      }
    } catch (e) {
      throw UnverifiedSaveException('$e');
    }
    throw UnverifiedSaveException('${response['Code']}: ${response['Msg']}');
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final post = client?.post ?? http.post;
    final response = await post(
      Uri.https(_host, path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Reads the `{Msg, Code, Data}` response. Code `100` means success.
  static List<Koordinat> parse(Map<String, dynamic> response) {
    if (response['Code'] != '100') {
      throw Exception('${response['Code']}: ${response['Msg']}');
    }
    return (response['Data'] as List<dynamic>? ?? const [])
        .map((e) => Koordinat.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class UnverifiedSaveException implements Exception {
  const UnverifiedSaveException(this.detail);

  final String detail;

  @override
  String toString() => 'UnverifiedSaveException: $detail';
}
