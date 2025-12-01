-- ============================================
-- Seed data for categorias_plato
-- ============================================

-- Insert common Peruvian food categories
INSERT INTO categorias_plato (nombre) VALUES
  ('Entradas'),
  ('Ceviches'),
  ('Sopas'),
  ('Platos de Fondo'),
  ('Carnes'),
  ('Pescados y Mariscos'),
  ('Pastas'),
  ('Postres'),
  ('Bebidas'),
  ('Especiales')
ON CONFLICT (nombre) DO NOTHING;
