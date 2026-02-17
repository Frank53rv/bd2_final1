-- Tabla productos
CREATE TABLE sc_vergara.productos (
    producto_id SERIAL PRIMARY KEY,
    nombre VARCHAR(255),
    precio NUMERIC(12,2),
    stock INTEGER,
    actualizado_por VARCHAR(255),
    actualizado_el TIMESTAMP
);

-- Tabla log_productos
CREATE TABLE sc_vergara.log_productos (
    log_id SERIAL PRIMARY KEY,
    producto_id INTEGER REFERENCES sc_vergara.productos(producto_id),
    nombre_old VARCHAR(255),
    precio_old NUMERIC(12,2),
    stock_old INTEGER,
    accion VARCHAR(10) CHECK (accion IN ('UPDATE', 'DELETE')),
    realizado_por VARCHAR(255),
    realizado_el TIMESTAMP
);
