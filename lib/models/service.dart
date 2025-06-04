class Service {
  final String id;
  final String? name;
  final bool isActive;
  final String type;
  final int? max;
  final int? sort;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? description;

  Service({
    required this.id,
    this.name,
    required this.isActive,
    required this.type,
    this.max,
    this.sort,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.description,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'],
      isActive: json['is_active'] ?? false,
      type: json['type'] ?? '',
      max: json['max'],
      sort: json['sort'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt:
          json['deleted_at'] != null
              ? DateTime.parse(json['deleted_at'])
              : null,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'is_active': isActive,
      'type': type,
      'max': max,
      'sort': sort,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'description': description,
    };
  }
}
