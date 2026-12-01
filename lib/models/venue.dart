/// Model representing a Venue (Lokasi / Gedung Olahraga)
class Venue {
  final String id;
  final String name;
  final String location;
  final String? contactNumber;

  const Venue({
    required this.id,
    required this.name,
    required this.location,
    this.contactNumber,
  });

  Venue copyWith({
    String? id,
    String? name,
    String? location,
    String? contactNumber,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      contactNumber: contactNumber ?? this.contactNumber,
    );
  }
}
