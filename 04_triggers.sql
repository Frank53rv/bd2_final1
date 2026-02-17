-- Función para el trigger de UPDATE
CREATE OR REPLACE FUNCTION sc_vergara.fn_trg_update_producto()
RETURNS TRIGGER AS $$
BEGIN
    -- Insertar en log_productos los valores previos
    INSERT INTO sc_vergara.log_productos (
        producto_id,
        nombre_old,
        precio_old,
        stock_old,
        accion,
        realizado_por,
        realizado_el
    ) VALUES (
        OLD.producto_id,
        OLD.nombre,
        OLD.precio,
        OLD.stock,
        'UPDATE',
        NEW.actualizado_por,
        NOW()
    );
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger AFTER UPDATE que se activa solo si el precio cambia
CREATE TRIGGER trg_update_producto
AFTER UPDATE ON sc_vergara.productos
FOR EACH ROW
WHEN (OLD.precio IS DISTINCT FROM NEW.precio)
EXECUTE FUNCTION sc_vergara.fn_trg_update_producto();

-- Función para el trigger de DELETE
CREATE OR REPLACE FUNCTION sc_vergara.fn_trg_delete_producto()
RETURNS TRIGGER AS $$
BEGIN
    -- Insertar en log_productos los valores previos
    INSERT INTO sc_vergara.log_productos (
        producto_id,
        nombre_old,
        precio_old,
        stock_old,
        accion,
        realizado_por,
        realizado_el
    ) VALUES (
        OLD.producto_id,
        OLD.nombre,
        OLD.precio,
        OLD.stock,
        'DELETE',
        OLD.actualizado_por,
        NOW()
    );
    
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- Trigger BEFORE DELETE
CREATE TRIGGER trg_delete_producto
BEFORE DELETE ON sc_vergara.productos
FOR EACH ROW
EXECUTE FUNCTION sc_vergara.fn_trg_delete_producto();
