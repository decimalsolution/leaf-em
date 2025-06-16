class Plant {
  String name;
  String? imagePath;
  String description;
  String? address;
  String? location;
  String? careInstructions;
  String? category;

  Plant({
    required this.name,
    this.imagePath,
    required this.description,
    this.address,
    this.location,
    this.careInstructions,
    this.category,
  });
}
