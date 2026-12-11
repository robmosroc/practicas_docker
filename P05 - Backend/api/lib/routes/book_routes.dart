
import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/libros_service.dart';
import '../utils/json_response.dart';

// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerBookRoutes(
  Router router,
  LibrosService service,
) {

  // GET /api/books
  // Obtener todos los libros.

  router.get('/api/books', (Request request) async {
    try {
      final books = await service.getAllLibros();

      return jsonResponse({
        'total': books.length,
        'data': books.map((book) => book.toJson()).toList(),
      });
    } catch (error) {
      return _handleError(error);
    }
  });

  // GET /api/books/:id
  // Obtener un libro por ID.

  router.get('/api/books/<id>', (
    Request request,
    String id,
  ) async {
    final bookId = int.tryParse(id);

    if (bookId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final book = await service.getLibroById(bookId);

      if (book == null) {
        return jsonResponse(
          {'error': 'Libro no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': book.toJson(),
      });
    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );
    } catch (error) {
      return _handleError(error);
    }
  });

  // POST /api/books
  // Crear un libro.

  router.post('/api/books', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final titulo = body['titulo'];
    final autor = body['autor'];
    final anio = body['anio'];
    final idBiblioteca = body['id_biblioteca'];

    if (titulo is! String ||
        autor is! String ||
        anio is! num ||
        idBiblioteca is! num) {
      return jsonResponse(
        {
          'error': 'Los campos titulo, autor, anio e id_biblioteca son obligatorios.',
        },
        statusCode: 400,
      );
    }

    try {
      final book = await service.createLibro(
        titulo: titulo,
        autor: autor,
        anio: anio.toInt(),
        idBiblioteca: idBiblioteca.toInt(),
      );

      return jsonResponse(
        {'data': book.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/books/${book.id}',
        },
      );
    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );
    } catch (error) {
      return _handleError(error);
    }
  });

  // PUT /api/books/:id
  // Actualizar un libro.

  router.put('/api/books/<id>', (
    Request request,
    String id,
  ) async {
    final bookId = int.tryParse(id);

    if (bookId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final titulo = body['titulo'];
    final autor = body['autor'];
    final anio = body['anio'];
    final idBiblioteca = body['id_biblioteca'];

    if (titulo is! String ||
        autor is! String ||
        anio is! num ||
        idBiblioteca is! num) {
      return jsonResponse(
        {
          'error': 'Los campos titulo, autor, anio e id_biblioteca son obligatorios.',
        },
        statusCode: 400,
      );
    }

    try {
      final book = await service.updateLibro(
        id: bookId,
        titulo: titulo,
        autor: autor,
        anio: anio.toInt(),
        idBiblioteca: idBiblioteca.toInt(),
      );

      if (book == null) {
        return jsonResponse(
          {'error': 'Libro no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': book.toJson(),
      });
    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );
    } catch (error) {
      return _handleError(error);
    }
  });
}

// ===================================
// VALIDACIÓN DEL CUERPO JSON
// ===================================

class _JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const _JsonBodyResult.success(this.data)
      : errorResponse = null;

  const _JsonBodyResult.failure(this.errorResponse)
      : data = null;
}

Future<_JsonBodyResult> _readJsonBody(
  Request request,
) async {

  // Comprobar Content-Type.
  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      ),
    );
  }

  // Decodificar JSON.
  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());
  } on FormatException {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'El cuerpo no contiene JSON válido.'},
        statusCode: 400,
      ),
    );
  }

  // Comprobar que sea un objeto JSON.
  if (decoded is! Map<String, dynamic>) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      ),
    );
  }

  return _JsonBodyResult.success(decoded);
}

// ===================================
// GESTIÓN DE ERRORES
// ===================================

Response _handleError(Object error) {
  stderr.writeln('Error en BooksRepository/BooksService: $error');

  if (error is ServerException && error.code == '23503') {
    return jsonResponse(
      {'error': 'La biblioteca indicada no existe.'},
      statusCode: 400,
    );
  }

  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}
