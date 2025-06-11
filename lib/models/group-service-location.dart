import 'package:leaf_em/models/service-location.dart';
import 'package:leaf_em/models/service.dart';

class GroupServiceLocation {
  final String id;

  final String? type;
  final List<ServiceLocation> locations;

  GroupServiceLocation({required this.id, this.type, required this.locations});

  factory GroupServiceLocation.fromJson(Map<String, dynamic> json) {
    return GroupServiceLocation(
      id: json['_id'],
      type: json['type'],
      locations:
          json['locations']
              .map((location) => ServiceLocation.fromJson(location))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'type': type,
      'locations': locations.map((location) => location.toJson()).toList(),
    };
  }
}
