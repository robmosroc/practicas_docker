class Library {
  final int id;
  final String name;
  final String address;

  const Library({
    required this.id,
    required this.name,
    required this.address,
  });

  // Construir una bibilioteca a partir de un registro de PostgreSQL.
  factory Library.fromMap(Map<String, dynamic> map) {
    return Library(
      id: (map['id_biblioteca'] as num).toInt(),
      name: map['nombre'] as String,
      address: map['direccion'] as String,
    );
  }

  // Convertir la biblioteca en un objeto JSON.
  Map<String, dynamic> toJson() {
    return {
      'id_biblioteca': id,
      'nombre': name,
      'direccion': address,
    };
  }
}