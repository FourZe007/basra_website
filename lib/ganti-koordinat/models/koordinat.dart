/// A store whose coordinate can be changed, with the salesman visits to it.
///
/// Field names in [Koordinat.fromJson] follow the API response.
class Koordinat {
  const Koordinat({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.mapUrl,
    this.visits = const [],
  });

  factory Koordinat.fromJson(Map<String, dynamic> json) => Koordinat(
        id: json['CustomerID'] as String? ?? '',
        name: json['CName'] as String? ?? '',
        address: json['CAddress'] as String? ?? '',
        city: json['CCity'] as String? ?? '',
        latitude: (json['Lat'] as num?)?.toDouble(),
        longitude: (json['Lng'] as num?)?.toDouble(),
        mapUrl: json['GMap'] as String? ?? '',
        visits: (json['Detail'] as List<dynamic>? ?? const [])
            .map((e) => KunjunganSales.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final String id;
  final String name;
  final String address;
  final String city;
  final double? latitude;
  final double? longitude;
  final String mapUrl;
  final List<KunjunganSales> visits;

  /// The same store at a new coordinate, with the map link moved along.
  Koordinat moveTo(double latitude, double longitude) => Koordinat(
        id: id,
        name: name,
        address: address,
        city: city,
        latitude: latitude,
        longitude: longitude,
        mapUrl: 'https://maps.google.com/?q=$latitude,$longitude',
        visits: visits,
      );
}

/// One salesman visit from the store's `Detail` list.
class KunjunganSales {
  const KunjunganSales({
    required this.employeeId,
    required this.name,
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.latitude,
    required this.longitude,
    required this.mapUrl,
  });

  factory KunjunganSales.fromJson(Map<String, dynamic> json) => KunjunganSales(
        employeeId: json['EmployeeID'] as String? ?? '',
        name: json['EName'] as String? ?? '',
        date: json['TransDate'] as String? ?? '',
        checkIn: json['CheckIn'] as String? ?? '',
        checkOut: json['CheckOut'] as String? ?? '',
        latitude: (json['Lat'] as num?)?.toDouble(),
        longitude: (json['Lng'] as num?)?.toDouble(),
        mapUrl: json['GMap'] as String? ?? '',
      );

  final String employeeId;
  final String name;
  final String date;
  final String checkIn;
  final String checkOut;
  final double? latitude;
  final double? longitude;
  final String mapUrl;
}
