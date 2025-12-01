-- ============================================
--  TABLA: usuarios  (clientes y personal)
-- ============================================
CREATE TABLE usuarios (
  id         BIGSERIAL PRIMARY KEY,
  auth_uuid  UUID UNIQUE,  -- UUID de Supabase Auth (puente)
  nombre     VARCHAR(150) NOT NULL,
  email      VARCHAR(150) UNIQUE,
  telefono   VARCHAR(30),
  rol        VARCHAR(20) NOT NULL,   -- CLIENTE, ADMIN, COCINA, EMPLEADO, GERENTE
  creado_en  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================
--  TABLA: mesas
-- ============================================
CREATE TABLE mesas (
  id         BIGSERIAL PRIMARY KEY,
  numero     VARCHAR(10) NOT NULL,
  capacidad  INT NOT NULL,
  es_activa  BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================
--  TABLA: categorias_plato
-- ============================================
CREATE TABLE categorias_plato (
  id      BIGSERIAL PRIMARY KEY,
  nombre  VARCHAR(100) NOT NULL UNIQUE
);

-- ============================================
--  TABLA: platos
-- ============================================
CREATE TABLE platos (
  id              BIGSERIAL PRIMARY KEY,
  nombre          VARCHAR(150) NOT NULL,
  descripcion     TEXT,
  precio_base     NUMERIC(10,2) NOT NULL,
  categoria_id    BIGINT REFERENCES categorias_plato(id),
  origen          VARCHAR(150),     -- región / ciudad
  es_activo       BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en       TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================
--  TABLA: ingredientes
-- ============================================
CREATE TABLE ingredientes (
  id             BIGSERIAL PRIMARY KEY,
  nombre         VARCHAR(150) NOT NULL,
  unidad_medida  VARCHAR(20) NOT NULL,        -- g, ml, unidad, etc.
  costo_unitario NUMERIC(10,4) NOT NULL       -- costo por unidad_medida
);

-- ============================================
--  TABLA: plato_ingrediente (receta)
-- ============================================
CREATE TABLE plato_ingrediente (
  plato_id        BIGINT REFERENCES platos(id) ON DELETE CASCADE,
  ingrediente_id  BIGINT REFERENCES ingredientes(id) ON DELETE RESTRICT,
  cantidad        NUMERIC(10,3) NOT NULL,     -- en unidad_medida
  PRIMARY KEY (plato_id, ingrediente_id)
);

-- ============================================
--  TABLA: stock_ingrediente
-- ============================================
CREATE TABLE stock_ingrediente (
  id               BIGSERIAL PRIMARY KEY,
  ingrediente_id   BIGINT REFERENCES ingredientes(id) ON DELETE CASCADE,
  cantidad_actual  NUMERIC(10,3) NOT NULL DEFAULT 0,
  stock_minimo     NUMERIC(10,3) NOT NULL DEFAULT 0,
  actualizado_por  BIGINT REFERENCES usuarios(id),
  actualizado_en   TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================
--  TABLA: promociones
-- ============================================
CREATE TABLE promociones (
  id               BIGSERIAL PRIMARY KEY,
  titulo           VARCHAR(150) NOT NULL,
  descripcion      TEXT,
  tipo_descuento   VARCHAR(20) NOT NULL,      -- PORCENTAJE, FIJO
  valor_descuento  NUMERIC(10,2) NOT NULL,
  fecha_inicio     DATE NOT NULL,
  fecha_fin        DATE,
  es_activo        BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================
--  TABLA: promocion_plato
-- ============================================
CREATE TABLE promocion_plato (
  promocion_id BIGINT REFERENCES promociones(id) ON DELETE CASCADE,
  plato_id     BIGINT REFERENCES platos(id) ON DELETE CASCADE,
  PRIMARY KEY (promocion_id, plato_id)
);

-- ============================================
--  TABLA: menus_dia  (platos del día)
-- ============================================
CREATE TABLE menus_dia (
  id          BIGSERIAL PRIMARY KEY,
  fecha       DATE NOT NULL,
  plato_id    BIGINT REFERENCES platos(id) ON DELETE CASCADE,
  precio      NUMERIC(10,2) NOT NULL,
  es_especial BOOLEAN NOT NULL DEFAULT FALSE
);

-- ============================================
--  TABLAS: festividades y festividad_plato
-- ============================================
CREATE TABLE festividades (
  id           BIGSERIAL PRIMARY KEY,
  nombre       VARCHAR(150) NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin    DATE NOT NULL
);

CREATE TABLE festividad_plato (
  festividad_id BIGINT REFERENCES festividades(id) ON DELETE CASCADE,
  plato_id      BIGINT REFERENCES platos(id) ON DELETE CASCADE,
  PRIMARY KEY (festividad_id, plato_id)
);

-- ============================================
--  TABLA: reservas (mesa o takeaway)
-- ============================================
CREATE TABLE reservas (
  id            BIGSERIAL PRIMARY KEY,
  cliente_id    BIGINT REFERENCES usuarios(id),   -- rol = CLIENTE
  mesa_id       BIGINT REFERENCES mesas(id),
  fecha_hora    TIMESTAMP NOT NULL,
  num_personas  INT,
  tipo          VARCHAR(20) NOT NULL,             -- MESA, TAKEAWAY
  estado        VARCHAR(20) NOT NULL,             -- PENDIENTE, CONFIRMADA, CANCELADA, COMPLETADA
  notas         TEXT,
  creado_en     TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================
--  TABLA: pedidos
-- ============================================
CREATE TABLE pedidos (
  id                 BIGSERIAL PRIMARY KEY,
  cliente_id         BIGINT REFERENCES usuarios(id),
  reserva_id         BIGINT REFERENCES reservas(id),
  tipo               VARCHAR(20) NOT NULL,         -- MESA, TAKEAWAY
  estado             VARCHAR(20) NOT NULL,         -- PENDIENTE, EN_PREPARACION, LISTO, ENTREGADO, CANCELADO
  total_bruto        NUMERIC(10,2) NOT NULL DEFAULT 0,
  descuento_total    NUMERIC(10,2) NOT NULL DEFAULT 0,
  total_neto         NUMERIC(10,2) NOT NULL DEFAULT 0,
  creado_en          TIMESTAMP NOT NULL DEFAULT NOW(),
  atendido_por       BIGINT REFERENCES usuarios(id), -- mesero / empleado
  cocina_responsable BIGINT REFERENCES usuarios(id)  -- personal cocina
);

-- ============================================
--  TABLA: pedido_detalle
-- ============================================
CREATE TABLE pedido_detalle (
  id              BIGSERIAL PRIMARY KEY,
  pedido_id       BIGINT REFERENCES pedidos(id) ON DELETE CASCADE,
  plato_id        BIGINT REFERENCES platos(id),
  cantidad        INT NOT NULL,
  precio_unitario NUMERIC(10,2) NOT NULL,
  costo_unitario  NUMERIC(10,4),
  subtotal        NUMERIC(10,2) NOT NULL
);

-- ============================================
--  ÍNDICES ÚTILES
-- ============================================
CREATE INDEX idx_menus_dia_fecha ON menus_dia(fecha);
CREATE INDEX idx_promociones_activa ON promociones(es_activo, fecha_inicio, fecha_fin);
CREATE INDEX idx_reservas_fecha ON reservas(fecha_hora);
CREATE INDEX idx_pedidos_estado ON pedidos(estado);
CREATE INDEX idx_pedidos_cliente ON pedidos(cliente_id);
CREATE INDEX idx_pedido_detalle_pedido ON pedido_detalle(pedido_id);