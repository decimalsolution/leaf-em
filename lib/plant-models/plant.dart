class Plant {
  final String name;
  final String description;
  final String? imagePath;
  final String? address;
  final String? location;
  final String? careInstructions;

  Plant({
    required this.name,
    required this.description,
    this.imagePath,
    this.address,
    this.location,
    this.careInstructions,
  });
}
