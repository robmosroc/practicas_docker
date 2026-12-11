import '../models/book.dart';
import '../repositories/libros_repository.dart';


class LibrosService {
  final LibrosRepository _repository;

  LibrosService(this._repository);

  // Obtener todos los libros.
  Future<List<Book>> getAllLibros() {
    return _repository.findAll();
  }

  // Obtener un libro por identificador.
  Future<Book?> getLibroById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear un libro.
  Future<Book> createLibro({
    required String titulo,
    required String autor,
    required int anio,
    required int idBiblioteca,
  }) async {
    final cleanTitulo = _validateTitulo(titulo);
    final cleanAutor = _validateAutor(autor);

    _validateAnio(anio);
    _validateId(idBiblioteca);

    return _repository.create(
      titulo: cleanTitulo,
      autor: cleanAutor,
      anio: anio,
      idBiblioteca: idBiblioteca,
    );
  }

  // Actualizar un libro.
  Future<Book?> updateLibro({
    required int id,
    required String titulo,
    required String autor,
    required int anio,
    required int idBiblioteca,
  }) async {
    _validateId(id);

    final cleanTitulo = _validateTitulo(titulo);
    final cleanAutor = _validateAutor(autor);

    _validateAnio(anio);
    _validateId(idBiblioteca);

    return _repository.update(
      id: id,
      titulo: cleanTitulo,
      autor: cleanAutor,
      anio: anio,
      idBiblioteca: idBiblioteca,
    );
  }

  // Eliminar un libro.
  Future<bool> deleteLibro(int id) {
    _validateId(id);
    return _repository.delete(id);
  }

  // Obtener los libros de una biblioteca.
  Future<List<Book>> getLibrosByBiblioteca(int idBiblioteca) {
    _validateId(idBiblioteca);
    return _repository.findByBiblioteca(idBiblioteca);
  }

  // Validar el identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError(
        'El identificador debe ser un número positivo.',
      );
    }
  }

  // Validar y normalizar el título.
  String _validateTitulo(String titulo) {
    final cleanTitulo = titulo.trim();

    if (cleanTitulo.isEmpty) {
      throw ArgumentError('El título es obligatorio.');
    }

    if (cleanTitulo.length > 100) {
      throw ArgumentError(
        'El título no puede superar los 100 caracteres.',
      );
    }

    return cleanTitulo;
  }

  // Validar y normalizar el autor.
  String _validateAutor(String autor) {
    final cleanAutor = autor.trim();

    if (cleanAutor.isEmpty) {
      throw ArgumentError('El autor es obligatorio.');
    }

    if (cleanAutor.length > 100) {
      throw ArgumentError(
        'El autor no puede superar los 100 caracteres.',
      );
    }

    return cleanAutor;
  }

  // Validar el año de publicación.
  void _validateAnio(int anio) {
    if (anio <= 0) {
      throw ArgumentError(
        'El año debe ser un número positivo.',
      );
    }

    if (anio > DateTime.now().year) {
      throw ArgumentError(
        'El año no puede ser posterior al año actual.',
      );
    }
  }
}
