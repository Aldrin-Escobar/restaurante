-- Migración para agregar el campo auth_uuid a la tabla usuarios
-- Esto permite usar el UUID de Supabase Auth sin cambiar el ID entero existente

-- Agregar la columna auth_uuid
ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS auth_uuid UUID UNIQUE;

-- Crear índice para búsquedas rápidas por auth_uuid
CREATE INDEX IF NOT EXISTS idx_usuarios_auth_uuid ON usuarios(auth_uuid);
