import '../models/library.dart';
import '../repositories/bibliotecas_repository.dart';

class BibliotecasService {
  final BibliotecasRepository _repository;

  BibliotecasService(this._repository);

  // Obtener todas las bibliotecas.
  Future<List<Library>> getAllBibliotecas() {
    return _repository.findAll();
  }

  // Obtener una biblioteca por identificador.
  Future<Library?> getBibliotecaById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear una biblioteca.
  Future<Library> createBiblioteca({
    required String nombre,
    required String direccion,
  }) async {
    final cleanNombre = _validateNombre(nombre);
    final cleanDireccion = _validateDireccion(direccion);

    return _repository.create(
      nombre: cleanNombre,
      direccion: cleanDireccion,
    );
  }

  // Actualizar una biblioteca.
  Future<Library?> updateBiblioteca({
    required int id,
    required String nombre,
    required String direccion,
  }) async {
    _validateId(id);

    final cleanNombre = _validateNombre(nombre);
    final cleanDireccion = _validateDireccion(direccion);

    return _repository.update(
      id: id,
      nombre: cleanNombre,
      direccion: cleanDireccion,
    );
  }

  // Eliminar una biblioteca.
  Future<bool> deleteBiblioteca(int id) {
    _validateId(id);
    return _repository.delete(id);
  }

  // Validar el identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError(
        'El identificador debe ser un número positivo.',
      );
    }
  }

  // Validar y normalizar el nombre.
  String _validateNombre(String nombre) {
    final cleanNombre = nombre.trim();

    if (cleanNombre.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    if (cleanNombre.length > 100) {
      throw ArgumentError(
        'El nombre no puede superar los 100 caracteres.',
      );
    }

    return cleanNombre;
  }

  // Validar y normalizar la dirección.
  String _validateDireccion(String direccion) {
    final cleanDireccion = direccion.trim();

    if (cleanDireccion.isEmpty) {
      throw ArgumentError('La dirección es obligatoria.');
    }

    if (cleanDireccion.length > 150) {
      throw ArgumentError(
        'La dirección no puede superar los 150 caracteres.',
      );
    }

    return cleanDireccion;
  }
}
