// One delivery address. Saved inside the user document (addresses list)
// and copied into each order.
class AddressModel {
  final String id;
  final String label; // Home, Work ...
  final String fullName;
  final String line1; // street address
  final String city;
  final String zipCode;
  final String phone;
  final double? lat;
  final double? lng;

  const AddressModel({
    required this.id,
    required this.label,
    required this.fullName,
    required this.line1,
    required this.city,
    required this.phone,
    this.zipCode = '',
    this.lat,
    this.lng,
  });

  // "42 Maple Avenue, Lahore"
  String get fullAddress => '$line1, $city';

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      fullName: map['fullName'] ?? '',
      line1: map['line1'] ?? '',
      city: map['city'] ?? '',
      zipCode: map['zipCode'] ?? '',
      phone: map['phone'] ?? '',
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
    );
  }

  // Addresses live inside another document, so they keep their own id.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'fullName': fullName,
      'line1': line1,
      'city': city,
      'zipCode': zipCode,
      'phone': phone,
      'lat': lat,
      'lng': lng,
    };
  }
}