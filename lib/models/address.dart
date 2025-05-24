class Address {
  final String id;
  final String userId;
  final String addressName;
  final String? streetAddress;
  final String? county;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? specialInstructions;
  final double? lat;
  final double? lng;
  final bool isPrimary;
  final String label;
  final String? appartmentNo;
  final String? address;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Address({
    required this.id,
    required this.userId,
    required this.addressName,
    this.streetAddress,
    this.county,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.specialInstructions,
    this.lat,
    this.lng,
    required this.isPrimary,
    required this.label,
    this.appartmentNo,
    this.address,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      addressName: json['address_name'] ?? '',
      streetAddress: json['street_address'],
      county: json['county'],
      city: json['city'],
      state: json['state'],
      postalCode: json['postal_code'],
      country: json['country'],
      specialInstructions: json['special_instructions'],
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      isPrimary: json['is_primary'] ?? false,
      label: json['label'] ?? '',
      appartmentNo: json['appartment_no'],
      address: json['address'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt:
          json['deleted_at'] != null
              ? DateTime.parse(json['deleted_at'])
              : null,
    );
  }

  Address copyWith({
    String? id,
    String? userId,
    String? addressName,
    String? streetAddress,
    String? county,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    String? specialInstructions,
    double? lat,
    double? lng,
    bool? isPrimary,
    String? label,
    String? appartmentNo,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return Address(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      addressName: addressName ?? this.addressName,
      streetAddress: streetAddress ?? this.streetAddress,
      county: county ?? this.county,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isPrimary: isPrimary ?? this.isPrimary,
      label: label ?? this.label,
      appartmentNo: appartmentNo ?? this.appartmentNo,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
