class ClothingContainer {
  final int? id;
  final double lat;
  final double lon;
  final String operator;
  final String description;
  final String address;
  final bool isFreeClothing;
  final bool isUserAdded;

  ClothingContainer({
    this.id,
    required this.lat,
    required this.lon,
    required this.operator,
    required this.description,
    required this.address,
    this.isFreeClothing = false,
    this.isUserAdded = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lat': lat,
      'lon': lon,
      'operator': operator,
      'description': description,
      'address': address,
      'is_free_clothing': isFreeClothing ? 1 : 0,
      'is_user_added': isUserAdded ? 1 : 0,
    };
  }

  factory ClothingContainer.fromMap(Map<String, dynamic> map) {
    return ClothingContainer(
      id: map['id'],
      lat: map['lat'],
      lon: map['lon'],
      operator: map['operator'],
      description: map['description'],
      address: map['address'],
      isFreeClothing: map['is_free_clothing'] == 1,
      isUserAdded: map['is_user_added'] == 1,
    );
  }

  factory ClothingContainer.fromJson(Map<String, dynamic> json) {
    return ClothingContainer(
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      operator: json['operator'] ?? 'Unbekannt',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      isFreeClothing: json['is_free_clothing'] ?? false,
      isUserAdded: json['is_user_added'] ?? false,
    );
  }
}
