-- Agregar columna foto a la tabla platos
ALTER TABLE platos ADD COLUMN IF NOT EXISTS foto TEXT;

-- Agregar algunos ingredientes de ejemplo si no existen
INSERT INTO ingredientes (nombre, unidad_medida, costo_unitario) 
VALUES 
  ('Pescado fresco', 'kg', 25.00),
  ('Limón', 'kg', 3.50),
  ('Cebolla morada', 'kg', 2.80),
  ('Ají limo', 'kg', 8.00),
  ('Cilantro', 'kg', 4.50),
  ('Camote', 'kg', 2.00),
  ('Choclo', 'kg', 3.00),
  ('Sal', 'kg', 1.50),
  ('Arroz', 'kg', 3.20),
  ('Pollo', 'kg', 12.00),
  ('Papa', 'kg', 2.50),
  ('Zanahoria', 'kg', 2.00),
  ('Tomate', 'kg', 3.50),
  ('Ajo', 'kg', 15.00),
  ('Aceite', 'litro', 8.00)
ON CONFLICT DO NOTHING;

-- Crear stock inicial para los ingredientes
INSERT INTO stock_ingrediente (ingrediente_id, cantidad_actual, stock_minimo)
SELECT id, 100.0, 10.0 FROM ingredientes
ON CONFLICT DO NOTHING;
