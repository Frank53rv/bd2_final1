        -- Vista que muestra información actual de productos con su historial de cambios
        CREATE OR REPLACE VIEW sc_vergara.vista_historial_productos AS
        SELECT 
            p.producto_id,
            p.nombre AS nombre_actual,
            p.precio AS precio_actual,
            p.stock AS stock_actual,
            p.actualizado_por,
            p.actualizado_el,
            l.log_id,
            l.nombre_old,
            l.precio_old,
            l.stock_old,
            l.accion,
            l.realizado_por,
            l.realizado_el,
            -- Campo calculado manejando NULL: si alguno es NULL, el resultado es NULL
            -- COALESCE convierte NULL a 0 para el cálculo si se desea evitar NULL en el resultado
            COALESCE(p.precio, 0) - COALESCE(l.precio_old, 0) AS diferencia_precio
        FROM sc_vergara.productos p
        LEFT JOIN sc_vergara.log_productos l ON p.producto_id = l.producto_id
        ORDER BY p.producto_id, l.realizado_el DESC;
