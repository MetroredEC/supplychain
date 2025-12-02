-- Esquema de base de datos para la plataforma de compras Metrored

-- Centros médicos
CREATE TABLE IF NOT EXISTS centros_medicos (
  id SERIAL PRIMARY KEY,
  nombre TEXT NOT NULL,
  codigo TEXT NOT NULL UNIQUE,
  ciudad TEXT,
  activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- Usuarios
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre TEXT,
  email TEXT NOT NULL UNIQUE,
  centro_id INTEGER REFERENCES centros_medicos(id),
  created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- Roles
CREATE TABLE IF NOT EXISTS roles (
  id SERIAL PRIMARY KEY,
  nombre TEXT NOT NULL UNIQUE
);

-- Asignación de roles a usuarios
CREATE TABLE IF NOT EXISTS user_roles (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  role_id INTEGER REFERENCES roles(id) ON DELETE CASCADE,
  centro_id INTEGER REFERENCES centros_medicos(id),
  PRIMARY KEY (user_id, role_id, centro_id)
);

-- Catálogo de ítems
CREATE TABLE IF NOT EXISTS items (
  id SERIAL PRIMARY KEY,
  codigo TEXT NOT NULL UNIQUE,
  descripcion TEXT NOT NULL,
  unidad_medida TEXT NOT NULL,
  tipo TEXT NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE
);

-- Kardex de stock (historial de movimientos)
CREATE TABLE IF NOT EXISTS stock_kardex (
  id SERIAL PRIMARY KEY,
  item_id INTEGER NOT NULL REFERENCES items(id),
  centro_id INTEGER NOT NULL REFERENCES centros_medicos(id),
  fecha TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  tipo_movimiento TEXT NOT NULL, -- ENTRADA, SALIDA, AJUSTE
  cantidad NUMERIC NOT NULL,
  saldo_resultante NUMERIC,
  referencia_tipo TEXT,
  referencia_id INTEGER
);

-- Vista de stock actual (puede implementarse como materialized view)
CREATE TABLE IF NOT EXISTS stock_actual (
  item_id INTEGER NOT NULL REFERENCES items(id),
  centro_id INTEGER NOT NULL REFERENCES centros_medicos(id),
  saldo_actual NUMERIC NOT NULL DEFAULT 0,
  PRIMARY KEY (item_id, centro_id)
);

-- Requisiciones de compra
CREATE TABLE IF NOT EXISTS requisiciones (
  id SERIAL PRIMARY KEY,
  centro_id INTEGER NOT NULL REFERENCES centros_medicos(id),
  solicitante_id UUID NOT NULL REFERENCES users(id),
  fecha_creacion TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  periodo TEXT, -- ej. 2025-12
  tipo_frecuencia TEXT, -- mensual, semanal, ad-hoc
  estado TEXT NOT NULL, -- BORRADOR, ENVIADA, EN_APROBACION, APROBADA, RECHAZADA, CANCELADA
  fecha_limite_envio DATE
);

-- Ítems incluidos en una requisición
CREATE TABLE IF NOT EXISTS requisicion_items (
  id SERIAL PRIMARY KEY,
  requisicion_id INTEGER NOT NULL REFERENCES requisiciones(id) ON DELETE CASCADE,
  item_id INTEGER NOT NULL REFERENCES items(id),
  cantidad_solicitada NUMERIC NOT NULL,
  justificacion TEXT,
  cantidad_aprobada NUMERIC
);

-- Registro de aprobaciones de requisiciones
CREATE TABLE IF NOT EXISTS aprobaciones (
  id SERIAL PRIMARY KEY,
  requisicion_id INTEGER NOT NULL REFERENCES requisiciones(id) ON DELETE CASCADE,
  aprobador_id UUID NOT NULL REFERENCES users(id),
  nivel INTEGER NOT NULL,
  estado TEXT NOT NULL, -- PENDIENTE, APROBADO, RECHAZADO
  fecha TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  comentario TEXT
);

-- Matriz de aprobación (por centro y rangos de monto)
CREATE TABLE IF NOT EXISTS matriz_aprobacion (
  id SERIAL PRIMARY KEY,
  centro_id INTEGER NOT NULL REFERENCES centros_medicos(id),
  monto_min NUMERIC NOT NULL,
  monto_max NUMERIC NOT NULL,
  rol_aprobador INTEGER NOT NULL REFERENCES roles(id)
);

-- Proveedores
CREATE TABLE IF NOT EXISTS proveedores (
  id SERIAL PRIMARY KEY,
  nombre_legal TEXT NOT NULL,
  ruc TEXT NOT NULL UNIQUE,
  direccion TEXT,
  telefono TEXT,
  email TEXT,
  estado TEXT NOT NULL, -- NUEVO, ACTIVO, INACTIVO, BLOQUEADO
  fecha_alta TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
);

-- Documentos asociados a proveedores (contratos, declaraciones)
CREATE TABLE IF NOT EXISTS proveedor_documentos (
  id SERIAL PRIMARY KEY,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id) ON DELETE CASCADE,
  tipo TEXT NOT NULL, -- declaracion_principios, contrato, RUC, etc.
  url_archivo TEXT NOT NULL,
  fecha_subida TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  vigente BOOLEAN NOT NULL DEFAULT TRUE
);

-- Calificaciones periódicas de proveedores
CREATE TABLE IF NOT EXISTS proveedor_calificaciones (
  id SERIAL PRIMARY KEY,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id) ON DELETE CASCADE,
  periodo TEXT NOT NULL,
  score_calidad NUMERIC,
  score_tiempo_entrega NUMERIC,
  score_precio NUMERIC,
  comentarios TEXT,
  evaluador_id UUID REFERENCES users(id)
);

-- Historial de eventos de proveedores
CREATE TABLE IF NOT EXISTS proveedor_historial_eventos (
  id SERIAL PRIMARY KEY,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id) ON DELETE CASCADE,
  tipo_evento TEXT NOT NULL, -- ALTA, RENOVACION_CONTRATO, NO_CONFORMIDAD, BLOQUEO
  fecha TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  detalle TEXT
);

-- Solicitudes de cotización (RFQ)
CREATE TABLE IF NOT EXISTS rfq (
  id SERIAL PRIMARY KEY,
  requisicion_id INTEGER NOT NULL REFERENCES requisiciones(id) ON DELETE CASCADE,
  creado_por UUID NOT NULL REFERENCES users(id),
  fecha_creacion TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  estado TEXT NOT NULL -- ABIERTO, CERRADO
);

-- Proveedores invitados a una RFQ
CREATE TABLE IF NOT EXISTS rfq_proveedores (
  id SERIAL PRIMARY KEY,
  rfq_id INTEGER NOT NULL REFERENCES rfq(id) ON DELETE CASCADE,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id),
  estado TEXT NOT NULL -- INVITADO, COTIZO, NO_RESPONDIO
);

-- Cotizaciones recibidas
CREATE TABLE IF NOT EXISTS cotizaciones (
  id SERIAL PRIMARY KEY,
  rfq_id INTEGER NOT NULL REFERENCES rfq(id) ON DELETE CASCADE,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id),
  fecha_recepcion TIMESTAMP WITHOUT TIME ZONE,
  validez_dias INTEGER,
  observaciones TEXT,
  moneda TEXT
);

-- Ítems de una cotización
CREATE TABLE IF NOT EXISTS cotizacion_items (
  id SERIAL PRIMARY KEY,
  cotizacion_id INTEGER NOT NULL REFERENCES cotizaciones(id) ON DELETE CASCADE,
  item_id INTEGER NOT NULL REFERENCES items(id),
  precio_unitario NUMERIC NOT NULL,
  plazo_entrega_dias INTEGER,
  observaciones TEXT
);

-- Órdenes de compra
CREATE TABLE IF NOT EXISTS ordenes_compra (
  id SERIAL PRIMARY KEY,
  numero_oc TEXT NOT NULL,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id),
  centro_id INTEGER NOT NULL REFERENCES centros_medicos(id),
  fecha_emision TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  estado TEXT NOT NULL, -- BORRADOR, ENVIADA_PROVEEDOR, EN_ENTREGA, ENTREGADA, FACTURA_ENVIADA_CONTABILIDAD, CERRADA
  monto_total NUMERIC,
  requiere_declaracion_principios BOOLEAN NOT NULL DEFAULT FALSE,
  requiere_contrato BOOLEAN NOT NULL DEFAULT FALSE
);

-- Ítems incluidos en una orden de compra
CREATE TABLE IF NOT EXISTS ordenes_compra_items (
  id SERIAL PRIMARY KEY,
  orden_id INTEGER NOT NULL REFERENCES ordenes_compra(id) ON DELETE CASCADE,
  item_id INTEGER NOT NULL REFERENCES items(id),
  cantidad NUMERIC NOT NULL,
  precio_unitario NUMERIC NOT NULL,
  subtotal NUMERIC NOT NULL
);

-- Recepciones de órdenes
CREATE TABLE IF NOT EXISTS recepciones (
  id SERIAL PRIMARY KEY,
  orden_id INTEGER NOT NULL REFERENCES ordenes_compra(id) ON DELETE CASCADE,
  fecha_recepcion TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  recibido_por UUID NOT NULL REFERENCES users(id),
  estado TEXT NOT NULL, -- COMPLETA, PARCIAL, RECHAZADA
  observaciones TEXT
);

-- Ítems recibidos en una recepción
CREATE TABLE IF NOT EXISTS recepcion_items (
  id SERIAL PRIMARY KEY,
  recepcion_id INTEGER NOT NULL REFERENCES recepciones(id) ON DELETE CASCADE,
  item_id INTEGER NOT NULL REFERENCES items(id),
  cantidad_recibida NUMERIC NOT NULL,
  cantidad_rechazada NUMERIC,
  motivo_rechazo TEXT
);

-- Incidencias relacionadas a una orden o proveedor
CREATE TABLE IF NOT EXISTS incidencias (
  id SERIAL PRIMARY KEY,
  orden_id INTEGER REFERENCES ordenes_compra(id),
  proveedor_id INTEGER REFERENCES proveedores(id),
  fecha TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  tipo TEXT NOT NULL, -- ATRASO, PRODUCTO_NO_CONFORME, FALTA_FACTURA, etc.
  detalle TEXT,
  estado TEXT NOT NULL -- ABIERTA, CERRADA
);

-- Facturas asociadas a una orden
CREATE TABLE IF NOT EXISTS facturas (
  id SERIAL PRIMARY KEY,
  orden_id INTEGER NOT NULL REFERENCES ordenes_compra(id) ON DELETE CASCADE,
  proveedor_id INTEGER NOT NULL REFERENCES proveedores(id),
  numero_factura TEXT NOT NULL,
  fecha_emision DATE,
  fecha_recepcion TIMESTAMP WITHOUT TIME ZONE,
  monto NUMERIC,
  url_factura TEXT,
  estado TEXT NOT NULL -- EN_REVISION_CONTABILIDAD, REGISTRADA, RECHAZADA
);

-- Bitácora de auditoría
CREATE TABLE IF NOT EXISTS audit_log (
  id SERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES users(id),
  fecha TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
  entidad TEXT NOT NULL,
  entidad_id INTEGER,
  accion TEXT NOT NULL,
  cambios_json JSONB
);

-- Parametrización del sistema
CREATE TABLE IF NOT EXISTS parametros_sistema (
  id SERIAL PRIMARY KEY,
  clave TEXT NOT NULL UNIQUE,
  valor TEXT
);
