import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddressFormData {
  final String? addressName;
  final String? fullAddress;
  final String? street1;
  final String? street2;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? apartmentNumber;
  final String? entryInstructions;
  final LatLng? coordinates;
  final double? radius; // For service areas
  final String? country;

  AddressFormData({
    this.addressName,
    this.fullAddress,
    this.street1,
    this.street2,
    this.city,
    this.state,
    this.zipCode,
    this.apartmentNumber,
    this.entryInstructions,
    this.coordinates,
    this.radius,
    this.country = 'US',
  });

  AddressFormData copyWith({
    String? addressName,
    String? fullAddress,
    String? street1,
    String? street2,
    String? city,
    String? state,
    String? zipCode,
    String? apartmentNumber,
    String? entryInstructions,
    LatLng? coordinates,
    double? radius,
    String? country,
  }) {
    return AddressFormData(
      addressName: addressName ?? this.addressName,
      fullAddress: fullAddress ?? this.fullAddress,
      street1: street1 ?? this.street1,
      street2: street2 ?? this.street2,
      city: city ?? this.city,
      state: state ?? this.state,
      zipCode: zipCode ?? this.zipCode,
      apartmentNumber: apartmentNumber ?? this.apartmentNumber,
      entryInstructions: entryInstructions ?? this.entryInstructions,
      coordinates: coordinates ?? this.coordinates,
      radius: radius ?? this.radius,
      country: country ?? this.country,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address_name': addressName,
      'label': addressName,
      'street_address': street1,
      'street2': street2,
      'city': city,
      'state': state,
      'postal_code': zipCode,
      'appartment_no': apartmentNumber,
      'special_instructions': entryInstructions,
      'address': fullAddress,
      'lat': coordinates?.latitude,
      'lng': coordinates?.longitude,
      'radius': radius,
      'country': country,
    };
  }

  static AddressFormData fromJson(Map<String, dynamic> json) {
    return AddressFormData(
      addressName: json['address_name'] ?? json['label'],
      fullAddress: json['address'],
      street1: json['street_address'],
      street2: json['street2'],
      city: json['city'],
      state: json['state'],
      zipCode: json['postal_code'],
      apartmentNumber: json['appartment_no'],
      entryInstructions: json['special_instructions'],
      coordinates:
          json['lat'] != null && json['lng'] != null
              ? LatLng(
                double.tryParse(json['lat'].toString()) ?? 0.0,
                double.tryParse(json['lng'].toString()) ?? 0.0,
              )
              : null,
      radius:
          json['radius'] != null
              ? double.tryParse(json['radius'].toString())
              : null,
      country: json['country'] ?? 'US',
    );
  }
}

class AddressFormConfig {
  final bool showApartmentField;
  final bool showEntryInstructions;
  final bool showRadiusSlider;
  final bool showFullAddressSearch;
  final String addressNameLabel;
  final String addressNamePlaceholder;
  final List<String> requiredFields;

  const AddressFormConfig({
    this.showApartmentField = false,
    this.showEntryInstructions = false,
    this.showRadiusSlider = false,
    this.showFullAddressSearch = true,
    this.addressNameLabel = 'Address Name',
    this.addressNamePlaceholder = 'Enter address name',
    this.requiredFields = const [
      'addressName',
      'street1',
      'city',
      'state',
      'zipCode',
    ],
  });

  static const AddressFormConfig parentConfig = AddressFormConfig(
    showApartmentField: true,
    showEntryInstructions: true,
    showRadiusSlider: false,
    addressNameLabel: 'Location Name',
    addressNamePlaceholder: 'Enter Location (Home/Office)',
    requiredFields: [
      'addressName',
      'street1',
      'city',
      'state',
      'zipCode',
      'apartmentNumber',
      'entryInstructions',
    ],
  );

  static const AddressFormConfig sitterConfig = AddressFormConfig(
    showApartmentField: false,
    showEntryInstructions: false,
    showRadiusSlider: true,
    addressNameLabel: 'Service Area Name',
    addressNamePlaceholder: 'Enter service area name',
  );

  static const AddressFormConfig regularAddressConfig = AddressFormConfig(
    showApartmentField: true,
    showEntryInstructions: true,
    showRadiusSlider: false,
    addressNameLabel: 'Address Name',
    addressNamePlaceholder: 'Address Name (e.g. Home, Work)',
    requiredFields: [
      'addressName',
      'street1',
      'city',
      'state',
      'zipCode',
      'apartmentNumber',
    ],
  );
}
