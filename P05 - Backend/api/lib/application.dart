
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'routes/health_routes.dart';
import 'routes/book_routes.dart';
import 'routes/library_routes.dart';

import 'services/libros_service.dart';
import 'services/bibliotecas_service.dart';

Handler createHandler({
  required LibrosService librosService,
  required BibliotecasService bibliotecasService,
}) {
  // Crear el router.
  final router = Router(
    notFoundHandler: (Request request) {
      return Response(
        404,
        body: 'Ruta no encontrada: /${request.url.path}',
      );
    },
  );

  // Registrar las rutas.
  registerHealthRoutes(router);

  registerBookRoutes(router, librosService);

  registerLibraryRoutes(router, bibliotecasService);

  // Construir la aplicación Shelf.
  return const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);
}
