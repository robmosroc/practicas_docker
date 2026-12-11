
import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/library.dart';

class BibliotecasRepository {
  final PostgresDatabase _database;

  BibliotecasRepository(this._database);

  // Obtener todas las bibliotecas.
  Future<List<Library>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT id_biblioteca, nombre, direccion
      FROM public.biblioteca
      ORDER BY id_biblioteca
      ''');

    return [
      for (final row in result)
        Library.fromMap(row.toColumnMap())
    ];
  }

  // Buscar una biblioteca por identificador.
  Future<Library?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id_biblioteca, nombre, direccion
        FROM public.biblioteca
        WHERE id_biblioteca = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) return null;

    return Library.fromMap(result.first.toColumnMap());
  }

  // Crear una biblioteca.
  Future<Library> create({
    required String nombre,
    required String direccion,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.biblioteca (nombre, direccion)
        VALUES (@nombre, @direccion)
        RETURNING id_biblioteca, nombre, direccion
        '''),
      parameters: {
        'nombre': nombre,
        'direccion': direccion,
      },
    );

    return Library.fromMap(result.first.toColumnMap());
  }

  // Actualizar una biblioteca.
  Future<Library?> update({
    required int id,
    required String nombre,
    required String direccion,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.biblioteca
        SET nombre = @nombre,
            direccion = @direccion
        WHERE id_biblioteca = @id
        RETURNING id_biblioteca, nombre, direccion
        '''),
      parameters: {
        'id': id,
        'nombre': nombre,
        'direccion': direccion,
      },
    );

    if (result.isEmpty) return null;

    return Library.fromMap(result.first.toColumnMap());
  }

  // Eliminar una biblioteca.
  Future<bool> delete(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        DELETE FROM public.biblioteca
        WHERE id_biblioteca = @id
        RETURNING id_biblioteca
        '''),
      parameters: {'id': id},
    );

    return result.isNotEmpty;
  }
}
