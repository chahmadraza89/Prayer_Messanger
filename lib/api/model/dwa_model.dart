class Dua {
  final int id;
  final String name;
  final String arabic;
  final String english;

  Dua({
    required this.id,
    required this.name,
    required this.arabic,
    required this.english,
  });

  factory Dua.fromJson(Map<String, dynamic> json) {
    return Dua(
      id: json['id'],
      name: json['name'],
      arabic: json['arabic'],
      english: json['english'],
    );
  }
}
