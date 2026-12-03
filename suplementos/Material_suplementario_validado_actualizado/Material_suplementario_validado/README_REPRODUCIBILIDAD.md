# Material suplementario validado

Este paquete reúne los datos y salidas que respaldan las Tablas 6–8 del manuscrito.

## Contenido principal
- `grafos_java_referencia/`: ocho grafos de referencia Java exportados (JSON).
- `comparacion_json/`: salidas JSON de Madge y dependency-cruiser.
- `tablas/benchmark_java.csv`: valores Java de la Tabla 8 del manuscrito.
- `tablas/resumen_comparacion_herramientas.csv`: medianas CLI de cinco repeticiones y conteos de comparación para la Tabla 7.
- `tablas/metricas_alcanzabilidad_recalculadas.csv`: Gini, concentración top 10 %, umbrales de 10/25/50 % y estadísticas recalculadas desde los grafos de referencia.
- `tablas/accesibilidad_desde_entradas_tabla6.csv`: agregados de accesibilidad transcritos de la Tabla 6 del manuscrito.
- `tablas/entry_modules_table6.csv` y `ENTRY_POINTS.md`: nombres y rutas de los módulos de entrada usados para reproducir la Tabla 6.
- `ast_audit/`: salidas AST por repositorio y archivos de concordancia AST–Java.
- `scripts/recalcular_metricas_alcanzabilidad.py`: script Python estándar para reproducir las métricas de concentración y criticidad.

## Reproducción de métricas
Desde esta carpeta:
```bash
python scripts/recalcular_metricas_alcanzabilidad.py
```
El script toma los grafos JSON de `grafos_java_referencia/` y escribe `tablas/metricas_alcanzabilidad_recalculadas.csv`.

Para cada módulo v, `Dep(v)` es el conjunto de OTROS módulos que pueden alcanzar v siguiendo las aristas dirigidas. El módulo v se excluye incluso cuando pertenece a un ciclo. El Gini se calcula sobre los tamaños de `Dep(v)`. El top 10 % usa `ceil(0.10*n)` módulos. La criticidad se evalúa como `|Dep(v)|/(n-1) >= θ`, con θ = 0.10, 0.25 y 0.50.

## Alcance de la accesibilidad desde entradas
`accesibilidad_desde_entradas_tabla6.csv` reproduce los agregados publicados en la Tabla 6. Los nombres y rutas concretos de los módulos de entrada, junto con el criterio de selección, se documentan ahora en `tablas/entry_modules_table6.csv` y `ENTRY_POINTS.md`. El CSV de accesibilidad conserva los agregados publicados; la nueva lista permite reconstruir los puntos de partida sin inferirlos de los grafos.

## Diferencia entre corridas Java
`tablas/benchmark_java.csv` contiene los valores de la Tabla 8: por ejemplo, Webpack Warshall = 21.500 ms y total = 23.091 ms. Existen otros CSV/JSON de ejecuciones distintas en el historial de trabajo; no deben mezclarse con esta tabla. Los tiempos de esos archivos no son necesariamente iguales porque corresponden a corridas diferentes.

## Herramientas CLI
`tablas/resumen_comparacion_herramientas.csv` conserva las medianas corregidas de cinco repeticiones. Los tiempos incluyen el arranque de Node.js y no son directamente comparables con el benchmark Java (10 calentamientos + 30 mediciones). No se midió memoria pico.

## Concordancia AST–Java
El archivo de concordancia separado registra 5,117 aristas AST dentro del alcance alineado, 5,117 aristas Java, 5,117 coincidencias y cero diferencias. Esto expresa acuerdo entre dos extractores bajo el alcance configurado, no exactitud absoluta frente a una verdad-terreno manual.
