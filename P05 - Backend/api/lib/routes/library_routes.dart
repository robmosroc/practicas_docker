
import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/bibliotecas_service.dart';
import '../utils/json_response.dart';

// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerLibraryRoutes(
  Router router,
  BibliotecasService service,
) {

  // GET /api/libraries
  // Obtener todas las bibliotecas.

  router.get('/api/libraries', (Request request) async {
    try {
      final libraries = await service.getAllBibliotecas();

      return jsonResponse({
        'total': libraries.length,
        'data': libraries.map((library) => library.toJson()).toList(),
      });
    } catch (error) {
      return _handleError(error);
    }
  });

  // GET /api/libraries/:id
  // Obtener una biblioteca por ID.

  router.get('/api/libraries/<id>', (
    Request request,
    String id,
  ) async {
    final libraryId = int.tryParse(id);

    if (libraryId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final library = await service.getBibliotecaById(libraryId);

      if (library == null) {
        return jsonResponse(
          {'error': 'Biblioteca no encontrada.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': library.toJson(),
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

  // POST /api/libraries
  // Crear una biblioteca.

  router.post('/api/libraries', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final nombre = body['nombre'];
    final direccion = body['direccion'];

    if (nombre is! String || direccion is! String) {
      return jsonResponse(
        {'error': 'Los campos nombre y direccion son obligatorios.'},
        statusCode: 400,
      );
    }

    try {
      final library = await service.createBiblioteca(
        nombre: nombre,
        direccion: direccion,
      );

      return jsonResponse(
        {'data': library.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/libraries/${library.id}',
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

  // PUT /api/libraries/:id
  // Actualizar una biblioteca.

  router.put('/api/libraries/<id>', (
    Request request,
    String id,
  ) async {
    final libraryId = int.tryParse(id);

    if (libraryId == null) {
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

    final nombre = body['nombre'];
    final direccion = body['direccion'];

    if (nombre is! String || direccion is! String) {
      return jsonResponse(
        {'error': 'Los campos nombre y direccion son obligatorios.'},
        statusCode: 400,
      );
    }

    try {
      final library = await service.updateBiblioteca(
        id: libraryId,
        nombre: nombre,
        direccion: direccion,
      );

      if (library == null) {
        return jsonResponse(
          {'error': 'Biblioteca no encontrada.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': library.toJson(),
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
  stderr.writeln('Error en LibrariesRepository/LibrariesService: $error');

  if (error is ServerException && error.code == '23503') {
    return jsonResponse(
      {
        'error': 'No se puede eliminar la biblioteca porque tiene libros asociados.',
      },
      statusCode: 409,
    );
  }

  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}
