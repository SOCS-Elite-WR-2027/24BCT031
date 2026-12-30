class SafePlace {
  final int? id;
  final String name;
  final String address;
  final String category;
  final String openingHours;
  final double? latitude;
  final double? longitude;
  final String note;
  final bool isSaved;
  final DateTime createdAt;

  const SafePlace({
    this.id,
    required this.name,
    required this.address,
    required this.category,
    required this.openingHours,
    this.latitude,
    this.longitude,
    this.note = '',
    this.isSaved = false,
    required this.createdAt,
  });

  SafePlace copyWith({
    int? id,
    String? name,
    String? address,
    String? category,
    String? openingHours,
    double? latitude,
    double? longitude,
    String? note,
    bool? isSaved,
    DateTime? createdAt,
  }) {
    return SafePlace(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      category: category ?? this.category,
      openingHours: openingHours ?? this.openingHours,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      note: note ?? this.note,
      isSaved: isSaved ?? this.isSaved,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'category': category,
        'opening_hours': openingHours,
        'latitude': latitude,
        'longitude': longitude,
        'note': note,
        'is_saved': isSaved ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory SafePlace.fromMap(Map<String, Object?> map) => SafePlace(
        id: map['id'] as int?,
        name: map['name'] as String,
        address: map['address'] as String,
        category: map['category'] as String,
        openingHours: map['opening_hours'] as String,
        latitude: map['latitude'] as double?,
        longitude: map['longitude'] as double?,
        note: map['note'] as String? ?? '',
        isSaved: (map['is_saved'] as int? ?? 0) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
