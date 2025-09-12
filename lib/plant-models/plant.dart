class Plant {
  String? id;
  String name;
  String? imagePath;
  String description;
  String? address;
  String? location;
  String? careInstructions;
  String? category;

  Plant({
    this.id,
    required this.name,
    this.imagePath,
    required this.description,
    this.address,
    this.location,
    this.careInstructions,
    this.category,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      imagePath: json['plantImage'] != null ? json['plantImage']['url'] : null,
      description: '', // Not available in current API response
      address: json['address']?.toString(),
      location: json['summary']?['locationLabel'],
      careInstructions: '', // Not available in current API response
      category: json['summary']?['categoryLabel'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'address': address,
      'location': location,
      'careInstructions': careInstructions,
      'category': category,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Plant && other.id == id;
  }

  @override
  int get hashCode => id?.hashCode ?? 0;
}
