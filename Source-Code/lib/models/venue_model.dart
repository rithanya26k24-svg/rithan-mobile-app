class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.capacity,
    required this.wheelchairAccessible,
    required this.hasParking,
    required this.hasMedicalSupport,
    required this.contactPerson,
    required this.contactPhone,
    this.notes = '',
  });

  final String id;
  final String name;
  final String address;
  final int capacity;
  final bool wheelchairAccessible;
  final bool hasParking;
  final bool hasMedicalSupport;
  final String contactPerson;
  final String contactPhone;
  final String notes;

  Venue copyWith({
    String? name,
    String? address,
    int? capacity,
    bool? wheelchairAccessible,
    bool? hasParking,
    bool? hasMedicalSupport,
    String? contactPerson,
    String? contactPhone,
    String? notes,
  }) {
    return Venue(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      capacity: capacity ?? this.capacity,
      wheelchairAccessible: wheelchairAccessible ?? this.wheelchairAccessible,
      hasParking: hasParking ?? this.hasParking,
      hasMedicalSupport: hasMedicalSupport ?? this.hasMedicalSupport,
      contactPerson: contactPerson ?? this.contactPerson,
      contactPhone: contactPhone ?? this.contactPhone,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'capacity': capacity,
        'wheelchairAccessible': wheelchairAccessible,
        'hasParking': hasParking,
        'hasMedicalSupport': hasMedicalSupport,
        'contactPerson': contactPerson,
        'contactPhone': contactPhone,
        'notes': notes,
      };

  factory Venue.fromJson(Map<String, dynamic> json) => Venue(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        capacity: json['capacity'] as int,
        wheelchairAccessible: (json['wheelchairAccessible'] as bool?) ?? true,
        hasParking: (json['hasParking'] as bool?) ?? true,
        hasMedicalSupport: (json['hasMedicalSupport'] as bool?) ?? false,
        contactPerson: (json['contactPerson'] as String?) ?? '',
        contactPhone: (json['contactPhone'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
      );
}
