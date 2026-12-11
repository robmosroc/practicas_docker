
class Book {
  final int id;
  final String title;
  final String author;
  final int year;
  final int libraryId;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.libraryId,
  });

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: (map['id_libro'] as num).toInt(),
      title: map['titulo'] as String,
      author: map['autor'] as String,
      year: (map['anio'] as num).toInt(),
      libraryId: (map['id_biblioteca'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_libro': id,
      'titulo': title,
      'autor': author,
      'anio': year,
      'id_biblioteca': libraryId,
    };
  }
}
