-- Función para actualizar producto y registrar en log
CREATE OR REPLACE FUNCTION sc_vergara.fn_actualizar_producto(
    p_id INT,
    p_nombre VARCHAR(80),
    p_precio NUMERIC,
    p_usuario VARCHAR(60),
    p_codigo_externo VARCHAR(40)
)
RETURNS VOID AS $$
DECLARE
    v_nombre_old VARCHAR(255);
    v_precio_old NUMERIC(12,2);
    v_stock_old INTEGER;
BEGIN
    -- Obtener los valores actuales del producto antes de actualizar
    SELECT nombre, precio, stock
    INTO v_nombre_old, v_precio_old, v_stock_old
    FROM sc_vergara.productos
    WHERE producto_id = p_id;
    
    -- Verificar que el producto existe
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Producto con ID % no encontrado', p_id;
    END IF;
    
    /*
     * JUSTIFICACIÓN: Se almacena p_codigo_externo en el campo realizado_por
     * concatenado con el usuario, ya que este campo representa la información
     * de quién o qué sistema realizó la acción. El código externo complementa
     * la trazabilidad al identificar el origen de la solicitud de actualización,
     * permitiendo auditar tanto el usuario responsable como el sistema/proceso
     * externo que originó el cambio. Formato: 'usuario [codigo_externo]'
        
    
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
        p_id,
        v_nombre_old,
        v_precio_old,
        v_stock_old,
        'UPDATE',
        p_usuario || ' [' || p_codigo_externo || ']',
        NOW()
    );
    
    -- Actualizar el producto con los nuevos valores
    UPDATE sc_vergara.productos
    SET nombre = p_nombre,
        precio = p_precio,
        actualizado_por = p_usuario,
        actualizado_el = NOW()
    WHERE producto_id = p_id;
    
END;
$$ LANGUAGE plpgsql;
Mira, la tabla log_productos no tiene un campo específico para guardar ese p_codigo_externo 
que nos pasan. Entonces, ¿qué hacemos? Lo pegamos junto con el nombre del usuario en realizado_por.
¿Por qué ahí? Porque realizado_por es el campo que dice "quién hizo esto". 
Y pues tiene sentido meter ahí también "desde dónde lo hizo" (el sistema externo, una app, un ERP, etc.).