class Inspection {
  int id;
  String propertyName;
  String description;
  String rating;
  double latitude;
  double longitude;
  String date;
  String photos;

  Inspection(
    this.id,
    this.propertyName,
    this.description,
    this.rating,
    this.latitude,
    this.longitude,
    this.date,
    this.photos,
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'property_name': propertyName,
      'description': description,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'date': date,
      'photos': photos,
    };
  }

  factory Inspection.fromMap(Map<String, dynamic> map) {
    return Inspection(
      map['id'],
      map['property_name'],
      map['description'],
      map['rating'],
      map['latitude'],
      map['longitude'],
      map['date'],
      map['photos'],
    );
  }
}
