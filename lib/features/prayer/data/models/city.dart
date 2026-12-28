class City {
  final String id;
  final String name;

  const City({required this.id, required this.name});

  /// Format API: `{"id": "...", "lokasi": "KOTA KEDIRI"}`.
  factory City.fromJson(Map<String, dynamic> json) {
    return City(id: json['id'] as String, name: json['lokasi'] as String);
  }

  Map<String, dynamic> toJson() => {'id': id, 'lokasi': name};
}
