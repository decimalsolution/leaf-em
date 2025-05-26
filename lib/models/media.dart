class Media {
  final String id;
  final String name;
  final String link;
  final String mediaType;
  final int size;
  final String? extension;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Media({
    required this.id,
    required this.name,
    required this.link,
    required this.mediaType,
    required this.size,
    this.extension,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      link: json['link'] ?? '',
      mediaType: json['media_type'] ?? '',
      size: json['size'] ?? 0,
      extension: json['extension'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt:
          json['deleted_at'] != null
              ? DateTime.tryParse(json['deleted_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'link': link,
      'media_type': mediaType,
      'size': size,
      'extension': extension,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }
}
