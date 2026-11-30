# Actividad 3 · El territorio en datos

**Estudiante:** Valentina Angulo Garces

**Grupo:** Grupo 09

**Integrantes:** Dylan David Gomez Martinez, Julio César Angulo Ramos, Valentina Angulo Garces

**Base de datos:** `geografia` (MySQL 8.0). Tablas: `continente`, `pais`, `departamento` y `ciudad`.

**Base de datos:** `geografia` (MySQL 8.0). Tablas: `continente`, `pais`, `departamento` y `ciudad`.

## Script

El script completo está en [actividad-3.sql](actividad-3.sql). Cada bloque está identificado con un comentario (`-- Pregunta 1`, `-- Paso común C1`, etc.) y sigue el orden de trabajo de la guía.

## Evidencias

### Consultas sobre la carga original

**Pregunta 1.** Ciudades con código DIVIPOLA entre 05000 y 05999, inclusive. Se usa `BETWEEN` con valores entre comillas porque `codigo_divipola` es `CHAR(5)` y conserva el cero inicial. Resultado: Medellín, Apartadó, Bello y Envigado.

![P1](evidencias/P1.png)

**Pregunta 2.** Países con al menos una ciudad registrada, sin repetir. Se unen `pais`, `departamento` y `ciudad`, y `DISTINCT` evita repetir el país por cada ciudad. Resultado: Colombia.

![P2](evidencias/P2.png)

**Copia sin cambios (`geografia_copia`).** Para ejecutar las preguntas 3, 4 y 8 sobre datos originales, se guardó la evidencia de C1, se recargó `data_geografia.sql`, se creó la copia con la misma estructura y claves foráneas, y se volvió a aplicar C1 en `geografia`. La copia tiene 6 continentes, 249 países, 82 departamentos y 48 ciudades.

![copia](evidencias/copia.png)

**Pregunta 3.** Directorio de divisiones administrativas y sus ciudades. La versión A parte de `departamento` con `LEFT JOIN`; la versión B parte de `ciudad` con `RIGHT JOIN` sobre `departamento`. Ambas conservan todas las divisiones (la tabla de divisiones queda del lado que se preserva) y dan 97 filas: 48 ciudades más 49 divisiones de Perú y Ecuador sin ciudades registradas (con `NULL`).

![P3A](evidencias/P3A.png)
![P3A1](evidencias/P3A1.png)
![P3B](evidencias/P3B.png)
![P3B1](evidencias/P3B1.png)
![P3-comprobacion](evidencias/P3-comprobacion.png)

**Pregunta 4.** Departamentos colombianos con más de dos ciudades, con `COUNT` y `HAVING`. Resultado: Antioquia (4), Valle del Cauca (4), Boyacá (3) y Santander (3).

![P4](evidencias/P4.png)

### Preparación común

**Paso C1.** Columna `poblacion_estimada` (`INT`, acepta `NULL`) con `CHECK` para valores mayores o iguales a cero.

![C1](evidencias/C1.png)

**Paso C2.** Columna `superficie_km2` (`DECIMAL(10,2)`, acepta `NULL`) con `CHECK` para valores mayores que cero.

![C2](evidencias/C2.png)

**Paso C3.** Columna `activo` (`TINYINT(1)`, `NOT NULL`, por defecto 1). Las 48 ciudades existentes quedaron activas.

![C3](evidencias/C3.png)

**Paso C4.** Columna `anio_referencia` (`SMALLINT UNSIGNED`, acepta `NULL`).

![C4](evidencias/C4.png)

**Paso C5.** `nombre` de `ciudad` pasó de 160 a 200 caracteres conservando `NOT NULL` y el índice único `uk_ciudad_depto_nombre`.

![C5](evidencias/C5.png)

**Paso C6.** Columna temporal `observaciones` (`VARCHAR(250)`) en `departamento`: se creó, se comprobó y se eliminó. Antes y después había 82 departamentos.

![C6](evidencias/C6.png)

**Paso C7.** Actualización de las diez ciudades con población, superficie y año 2026, identificadas por su código DIVIPOLA. Quedaron exactamente 10 ciudades con año 2026 y 38 sin tocar.

![C7-antes](evidencias/C7-antes.png)
![C7-cambios](evidencias/C7-cambios.png)
![C7-despues](evidencias/C7-despues.png)

**Paso C8.** Registro ficticio «Zona de Pruebas» (`CO-ZPR`, sin código local, tipo «Zona experimental») en Colombia.

![C8](evidencias/C8.png)

**Paso C9.** Ciudades ficticias Puerto Laboratorio (12000 habitantes, 40 km²) y Villa Ensayo (8000 habitantes, 25 km²), sin DIVIPOLA y con año 2026.

![C9](evidencias/C9.png)

### Consultas de análisis

**Pregunta 5.** Departamentos con al menos dos ciudades con población conocida y promedio superior a 300000. `COUNT(poblacion_estimada)` ignora los `NULL`, y `HAVING` filtra después de agrupar. Resultado: Antioquia (promedio 1.525.000) y Valle del Cauca (767.500).

![P5](evidencias/P5.png)

**Pregunta 6.** Los tres departamentos con mayor población acumulada conocida, excluyendo los que no tienen estimaciones y desempatando por nombre. Resultado: Valle del Cauca (3.070.000), Antioquia (3.050.000) y Nariño (515.000).

![P6](evidencias/P6.png)

### Operaciones de mantenimiento

**Pregunta 7.** Cambio a 2027 del año de referencia de las ciudades del Valle del Cauca con población y superficie conocidas (Buenaventura, Cali, Palmira y Tuluá). Se afectaron 4 filas.

![P7-antes](evidencias/P7-antes.png)
![P7-cambios](evidencias/P7-cambios.png)
![P7-despues](evidencias/P7-despues.png)

**Pregunta 8.** Intento de borrar el departamento Valle del Cauca en la copia desechable.

![P8-antes](evidencias/P8-antes.png)
![P8-error](evidencias/P8-error.png)
![P8-comprobacion](evidencias/P8-comprobacion.png)

La clave foránea `fk_ciudad_departamento` impide borrar un departamento mientras existan ciudades que lo referencian. MySQL rechazó el `DELETE` con el error 1451 y no se modificó ningún dato: la comprobación posterior muestra las mismas 48 ciudades y el departamento Valle del Cauca intacto. Así se evita dejar ciudades huérfanas. No se desactivó ninguna restricción de integridad.

## Notas

- En P7 el `UPDATE` se ejecutó dos veces; la segunda no modificó nada (`Rows matched: 4  Changed: 0`).
- Las preguntas 3, 4 y 8 se ejecutaron sobre `geografia_copia`, que conserva los datos originales sin cambios.
