
import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/book.dart';

class LibrosRepository {
  final PostgresDatabase _database;

  LibrosRepository(this._database);

  // Obtener todos los libros.
  Future<List<Book>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT id_libro, titulo, autor, anio, id_biblioteca
      FROM public.libro
      ORDER BY id_libro
      ''');

    return [
      for (final row in result)
        Book.fromMap(row.toColumnMap())
    ];
  }

  // Buscar un libro por identificador.
  Future<Book?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id_libro, titulo, autor, anio, id_biblioteca
        FROM public.libro
        WHERE id_libro = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) return null;

    return Book.fromMap(result.first.toColumnMap());
  }

  // Crear un libro.
  Future<Book> create({
    required String titulo,
    required String autor,
    required int anio,
    required int idBiblioteca,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.libro
          (titulo, autor, anio, id_biblioteca)
        VALUES
          (@titulo, @autor, @anio, @idBiblioteca)
        RETURNING id_libro, titulo, autor, anio, id_biblioteca
        '''),
      parameters: {
        'titulo': titulo,
        'autor': autor,
        'anio': anio,
        'idBiblioteca': idBiblioteca,
      },
    );

    return Book.fromMap(result.first.toColumnMap());
  }

  // Actualizar un libro.
  Future<Book?> update({
    required int id,
    required String titulo,
    required String autor,
    required int anio,
    required int idBiblioteca,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.libro
        SET titulo = @titulo,
            autor = @autor,
            anio = @anio,
            id_biblioteca = @idBiblioteca
        WHERE id_libro = @id
        RETURNING id_libro, titulo, autor, anio, id_biblioteca
        '''),
      parameters: {
        'id': id,
        'titulo': titulo,
        'autor': autor,
        'anio': anio,
        'idBiblioteca': idBiblioteca,
      },
    );

    if (result.isEmpty) return null;

    return Book.fromMap(result.first.toColumnMap());
  }

  // Eliminar un libro.
  Future<bool> delete(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        DELETE FROM public.libro
        WHERE id_libro = @id
        RETURNING id_libro
        '''),
      parameters: {'id': id},
    );

    return result.isNotEmpty;
  }

  // Obtener los libros de una biblioteca.
  Future<List<Book>> findByBiblioteca(int idBiblioteca) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id_libro, titulo, autor, anio, id_biblioteca
        FROM public.libro
        WHERE id_biblioteca = @idBiblioteca
        ORDER BY id_libro
        '''),
      parameters: {'idBiblioteca': idBiblioteca},
    );

    return [
      for (final row in result)
        Book.fromMap(row.toColumnMap())
    ];
  }
}
