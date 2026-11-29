    ON "fenix-solar".alertas (estado);



INSERT INTO "fenix-solar".dispositivos
(nombre, codigo, ubicacion, estado)
VALUES
('Arduino Fenix Solar', 'FENIX-001', 'Zona de monitoreo', 'activo')
ON CONFLICT (codigo) DO NOTHING;

SELECT *
FROM "fenix-solar".users


SELECT *
FROM "fenix-solar".mediciones
ORDER BY registrada_en DESC
LIMIT 5;


SELECT
    NOW() AS hora_actual,
    CURRENT_TIMESTAMP AS timestamp_actual,
    current_setting('TIMEZONE') AS zona_horaria;

SELECT
    column_name,
    data_type,
    column_default
FROM information_schema.columns
WHERE table_schema = 'fenix-solar'
AND table_name = 'mediciones'
AND column_name = 'registrada_en';


