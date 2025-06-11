import 'package:leaf_em/models/service.dart';

class ServiceLocation {
  final Service service;
  final double rate;

  ServiceLocation({required this.service, required this.rate});

  factory ServiceLocation.fromJson(Map<String, dynamic> json) {
    return ServiceLocation(
      service: Service.fromJson(json['service']),
      rate: (json['rate']).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'service': service.toJson(), 'rate': rate};
  }
}
