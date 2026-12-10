-- Insertar usuarios de demostración.

INSERT INTO biblioteca (nombre, direccion) VALUES
('Biblioteca Central', 'Calle Mayor 10'),
('Biblioteca Municipal', 'Calle Sol 5');

INSERT INTO libro (titulo, autor, anio, id_biblioteca) VALUES
('Don Quijote', 'Miguel de Cervantes', 1605, 1),
('La Celestina', 'Fernando de Rojas', 1499, 1),
('El Principito', 'Antoine de Saint-Exupéry', 1943, 2);