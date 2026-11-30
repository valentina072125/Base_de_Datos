-- =====================================================
-- Actividad 3 · El territorio en datos · Grupo 09
-- Estudiante: Valentina Angulo Garces
-- Integrantes: Dylan David Gomez Martinez, Julio César Angulo Ramos, Valentina Angulo Garces
-- Antes de empezar: importar data_geografia.sql (sin modificarlo)
-- NO ejecutar completo con SOURCE: el DELETE final da error a propósito.
-- =====================================================
USE geografia;

-- Pregunta 1: ciudades con DIVIPOLA entre 05000 y 05999 (inclusive)
SELECT id_ciudad, codigo_divipola, nombre
FROM ciudad
WHERE codigo_divipola BETWEEN '05000' AND '05999'
ORDER BY codigo_divipola;

-- Pregunta 2: países con al menos una ciudad, sin repetir
SELECT DISTINCT p.codigo_iso2, p.nombre
FROM pais p
JOIN departamento d ON d.id_pais = p.id_pais
JOIN ciudad c ON c.id_departamento = d.id_departamento
ORDER BY p.nombre;

-- Paso común C1: población estimada
ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT NULL,
  ADD CONSTRAINT chk_ciudad_poblacion CHECK (poblacion_estimada IS NULL OR poblacion_estimada >= 0);
DESCRIBE ciudad;

-- Preparación: copia local SIN cambios (para P3, P4 y P8).
-- Se creó después de guardar la evidencia de C1, recargando data_geografia.sql
-- y volviendo a aplicar C1 sobre geografia.
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE geografia_copia;
CREATE TABLE continente (id_continente TINYINT UNSIGNED PRIMARY KEY, nombre VARCHAR(50) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE pais (id_pais SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, id_continente TINYINT UNSIGNED NOT NULL, codigo_iso2 CHAR(2) NOT NULL UNIQUE, codigo_iso3 CHAR(3) NOT NULL UNIQUE, nombre VARCHAR(120) NOT NULL, KEY idx_pais_continente(id_continente), CONSTRAINT fk_pais_continente FOREIGN KEY(id_continente) REFERENCES continente(id_continente)) ENGINE=InnoDB;
CREATE TABLE departamento (id_departamento SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, id_pais SMALLINT UNSIGNED NOT NULL, codigo_iso3166_2 VARCHAR(12) NOT NULL UNIQUE, codigo_local VARCHAR(6) DEFAULT NULL, nombre VARCHAR(140) NOT NULL, tipo VARCHAR(35) NOT NULL, UNIQUE KEY uk_depto_nombre_pais(id_pais,nombre), KEY idx_depto_pais(id_pais), CONSTRAINT fk_depto_pais FOREIGN KEY(id_pais) REFERENCES pais(id_pais)) ENGINE=InnoDB;
CREATE TABLE ciudad (id_ciudad INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, id_departamento SMALLINT UNSIGNED NOT NULL, codigo_divipola CHAR(5) DEFAULT NULL UNIQUE, nombre VARCHAR(160) NOT NULL, UNIQUE KEY uk_ciudad_depto_nombre(id_departamento,nombre), KEY idx_ciudad_departamento(id_departamento), CONSTRAINT fk_ciudad_departamento FOREIGN KEY(id_departamento) REFERENCES departamento(id_departamento)) ENGINE=InnoDB;
INSERT INTO continente (id_continente, nombre) SELECT id_continente, nombre FROM geografia.continente;
INSERT INTO pais (id_pais, id_continente, codigo_iso2, codigo_iso3, nombre) SELECT id_pais, id_continente, codigo_iso2, codigo_iso3, nombre FROM geografia.pais;
INSERT INTO departamento (id_departamento, id_pais, codigo_iso3166_2, codigo_local, nombre, tipo) SELECT id_departamento, id_pais, codigo_iso3166_2, codigo_local, nombre, tipo FROM geografia.departamento;
INSERT INTO ciudad (id_ciudad, id_departamento, codigo_divipola, nombre) SELECT id_ciudad, id_departamento, codigo_divipola, nombre FROM geografia.ciudad;
-- Comprobación de la copia (debe dar 6, 249, 82 y 48)
SELECT (SELECT COUNT(*) FROM continente) AS continentes, (SELECT COUNT(*) FROM pais) AS paises,
       (SELECT COUNT(*) FROM departamento) AS departamentos, (SELECT COUNT(*) FROM ciudad) AS ciudades;

-- Pregunta 3 (sobre la copia sin cambios) - Versión A: partiendo de departamento
USE geografia_copia;
SELECT d.codigo_iso3166_2, d.nombre AS departamento, c.nombre AS ciudad
FROM departamento d
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
ORDER BY d.codigo_iso3166_2, c.nombre;

-- Pregunta 3 - Versión B: partiendo de ciudad
SELECT d.codigo_iso3166_2, d.nombre AS departamento, c.nombre AS ciudad
FROM ciudad c
RIGHT JOIN departamento d ON c.id_departamento = d.id_departamento
ORDER BY d.codigo_iso3166_2, c.nombre;

-- Pregunta 3 - Comprobación de que A y B dan el mismo conjunto (97, 97 y 49)
SELECT COUNT(*) AS filas_versionA
FROM departamento d LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento;
SELECT COUNT(*) AS filas_versionB
FROM ciudad c RIGHT JOIN departamento d ON c.id_departamento = d.id_departamento;
SELECT COUNT(*) AS divisiones_sin_ciudad
FROM departamento d LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.id_ciudad IS NULL;

-- Pregunta 4 (copia sin cambios): departamentos colombianos con más de 2 ciudades
SELECT d.nombre AS departamento, COUNT(c.id_ciudad) AS total_ciudades
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
GROUP BY d.id_departamento, d.nombre
HAVING COUNT(c.id_ciudad) > 2
ORDER BY total_ciudades DESC, d.nombre;

USE geografia;

-- Paso común C2: superficie en km2
ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL,
  ADD CONSTRAINT chk_ciudad_superficie CHECK (superficie_km2 IS NULL OR superficie_km2 > 0);
DESCRIBE ciudad;

-- Paso común C3: activo/inactivo
ALTER TABLE ciudad
  ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1,
  ADD CONSTRAINT chk_ciudad_activo CHECK (activo IN (0,1));
SELECT activo, COUNT(*) AS total FROM ciudad GROUP BY activo;

-- Paso común C4: año de referencia
ALTER TABLE ciudad ADD COLUMN anio_referencia SMALLINT UNSIGNED NULL;
DESCRIBE ciudad;

-- Paso común C5: nombre a 200 caracteres (conserva NOT NULL y el índice único)
ALTER TABLE ciudad MODIFY COLUMN nombre VARCHAR(200) NOT NULL;
DESCRIBE ciudad;
SHOW INDEX FROM ciudad WHERE Key_name = 'uk_ciudad_depto_nombre';

-- Paso común C6: columna temporal en departamento
SELECT COUNT(*) AS departamentos_antes FROM departamento;
ALTER TABLE departamento ADD COLUMN observaciones VARCHAR(250) NULL;
DESCRIBE departamento;
ALTER TABLE departamento DROP COLUMN observaciones;
DESCRIBE departamento;
SELECT COUNT(*) AS departamentos_despues FROM departamento;

-- Paso común C7: antes
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520','76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;
-- Paso común C7: cambios
UPDATE ciudad SET poblacion_estimada = 2500000, superficie_km2 = 380.00,  anio_referencia = 2026 WHERE codigo_divipola = '05001';
UPDATE ciudad SET poblacion_estimada = 550000,  superficie_km2 = 150.00,  anio_referencia = 2026 WHERE codigo_divipola = '05088';
UPDATE ciudad SET poblacion_estimada = 2200000, superficie_km2 = 560.00,  anio_referencia = 2026 WHERE codigo_divipola = '76001';
UPDATE ciudad SET poblacion_estimada = 310000,  superficie_km2 = 6078.00, anio_referencia = 2026 WHERE codigo_divipola = '76109';
UPDATE ciudad SET poblacion_estimada = 350000,  superficie_km2 = 1160.00, anio_referencia = 2026 WHERE codigo_divipola = '76520';
UPDATE ciudad SET poblacion_estimada = 210000,  superficie_km2 = 910.00,  anio_referencia = 2026 WHERE codigo_divipola = '76834';
UPDATE ciudad SET poblacion_estimada = 130000,  superficie_km2 = 3300.00, anio_referencia = 2026 WHERE codigo_divipola = '27001';
UPDATE ciudad SET poblacion_estimada = 320000,  superficie_km2 = 512.00,  anio_referencia = 2026 WHERE codigo_divipola = '19001';
UPDATE ciudad SET poblacion_estimada = 400000,  superficie_km2 = 1100.00, anio_referencia = 2026 WHERE codigo_divipola = '52001';
UPDATE ciudad SET poblacion_estimada = 115000,  superficie_km2 = 1700.00, anio_referencia = 2026 WHERE codigo_divipola = '52356';
-- Paso común C7: después
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE anio_referencia IS NOT NULL
ORDER BY codigo_divipola;
SELECT COUNT(*) AS ciudades_sin_tocar FROM ciudad WHERE anio_referencia IS NULL;

-- Paso común C8: Zona de Pruebas
INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'), 'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');
SELECT * FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR';

-- Paso común C9: dos ciudades ficticias
INSERT INTO ciudad (id_departamento, codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia)
VALUES
 ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'), NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
 ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'), NULL, 'Villa Ensayo', 8000, 25.00, 2026);
SELECT * FROM ciudad WHERE codigo_divipola IS NULL;

-- Pregunta 5: al menos 2 ciudades con población conocida y promedio > 300000
SELECT d.nombre AS departamento,
       COUNT(c.poblacion_estimada) AS ciudades_con_poblacion,
       ROUND(AVG(c.poblacion_estimada), 2) AS promedio_poblacion
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
GROUP BY d.id_departamento, d.nombre
HAVING COUNT(c.poblacion_estimada) >= 2 AND AVG(c.poblacion_estimada) > 300000
ORDER BY d.nombre;

-- Pregunta 6: tres departamentos con mayor población acumulada conocida
SELECT d.nombre AS departamento, SUM(c.poblacion_estimada) AS poblacion_acumulada
FROM departamento d
JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY poblacion_acumulada DESC, d.nombre ASC
LIMIT 3;

-- Pregunta 7: antes
SELECT c.nombre, c.poblacion_estimada, c.superficie_km2, c.anio_referencia
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-VAC'
  AND c.poblacion_estimada IS NOT NULL
  AND c.superficie_km2 IS NOT NULL;
-- Pregunta 7: cambio
UPDATE ciudad
SET anio_referencia = 2027
WHERE id_departamento = (SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-VAC')
  AND poblacion_estimada IS NOT NULL
  AND superficie_km2 IS NOT NULL;
-- Pregunta 7: después
SELECT c.nombre, c.poblacion_estimada, c.superficie_km2, c.anio_referencia
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-VAC';

-- Pregunta 8 (en la copia desechable). El DELETE debe ser rechazado (error 1451).
USE geografia_copia;
SELECT COUNT(*) AS ciudades_antes FROM ciudad;
SELECT * FROM departamento WHERE codigo_iso3166_2 = 'CO-VAC';
DELETE FROM departamento WHERE codigo_iso3166_2 = 'CO-VAC';
-- Comprobación posterior: ejecutar a mano si el script se detuvo en el error
SELECT COUNT(*) AS ciudades_despues FROM ciudad;
SELECT * FROM departamento WHERE codigo_iso3166_2 = 'CO-VAC';
