# Dependencias críticas en proyectos de software

Aplicación Java para analizar grafos dirigidos de dependencias JavaScript/TypeScript mediante DFS, Tarjan y Warshall. Incluye auditoría AST complementaria con TypeScript Compiler API.

## Requisitos
- JDK 17 o superior (el benchmark Java del manuscrito se ejecutó con JDK 24).
- Node.js 18 o superior; TypeScript 5.9.3.
- Eclipse u otro IDE Java.
- Internet durante la instalación inicial de TypeScript.

## Estructura
- `src/`: código fuente Java.
- `examples/`: ejemplos.
- `ast-audit/`: auditoría AST.
- `resultados/`: salidas originales del flujo Java/AST.
- `repositorios_fuente/`: copias de los ocho proyectos analizados.
- `suplementos/Material_suplementario_validado_actualizado.zip`: grafos JSON, salidas de Madge y dependency-cruiser, benchmark Java, métricas de alcanzabilidad, lista explícita de entradas de la Tabla 6 y auditoría AST–Java.
- `scripts/`: automatización.
- `INSTALAR_AST.bat`: instala TypeScript.
- `run.bat`: lanzador de Windows.
- `FUENTES.md`: enlaces y commits completos de los repositorios originales.

## Ejecutar la aplicación
Abra el proyecto Eclipse y ejecute `pe.utp.dependencias.Main` como Java Application. En Windows también puede utilizar `run.bat`.

## Auditoría AST
1. Ejecute `INSTALAR_AST.bat` una vez.
2. Abra la aplicación Java.
3. Pulse **Auditoría AST**.
4. Seleccione la raíz de un repositorio JavaScript/TypeScript.
5. Consulte `ast-results/ast_summary.json` y `ast-results/ast_imports.csv`.

La auditoría usa TypeScript Compiler API. Reconoce import/export, import-equals, `require()` literal e `import()` literal; no resuelve aliases de `tsconfig`, `package exports` ni imports calculados. La comparación AST-Java se interpreta como acuerdo entre extractores bajo alcance alineado, no como exactitud absoluta.

## Benchmark Java
El protocolo descrito en el manuscrito usa 10 calentamientos y 30 ejecuciones medidas, reportando medianas. Los valores de la Tabla 8 están en `suplementos/Material_suplementario_validado_actualizado.zip`, en `tablas/benchmark_java.csv`.

Para regenerar los grafos de referencia desde las copias locales, ejecute `Generar_Grafos_Java_8_Repositorios_PORTABLE.ps1` desde la raíz del repositorio. Por defecto utiliza `repositorios_fuente/` y escribe en `resultados/reproducibilidad_java/`. Revise `resumen_validacion_grafos.csv` antes de afirmar que la reproducción coincide.

## Datos comparativos
El ZIP suplementario contiene:
- `tablas/resumen_comparacion_herramientas.csv`: medianas de cinco repeticiones para Madge y dependency-cruiser.
- `comparacion_json/`: salidas JSON de ambas herramientas.
- `grafos_java_referencia/`: grafos de referencia Java.
- `tablas/metricas_alcanzabilidad_recalculadas.csv` y `scripts/recalcular_metricas_alcanzabilidad.py`: reproducción de Gini, top 10 % y umbrales de criticidad.

Los tiempos CLI incluyen el arranque de Node.js y no son directamente comparables con el benchmark Java. No se midió memoria pico. Los nombres y rutas de los módulos de entrada de la Tabla 6 están documentados en `tablas/entry_modules_table6.csv` dentro del ZIP suplementario. La concordancia AST–Java expresa acuerdo entre extractores bajo alcance alineado, no exactitud absoluta.

## Limitaciones
El extractor Java es léxico, no un parser completo. La alcanzabilidad estática no demuestra que un cambio cause fallos ni que un módulo inaccesible sea código muerto.

## Licencia y citación
- `LICENSE` aplica únicamente al código y documentación originales del proyecto.
- Las licencias de los ocho repositorios fuente y demás herramientas de terceros se mantienen por separado; véase `THIRD_PARTY_NOTICES.md`.
- `CITATION.cff` y `.zenodo.json` contienen metadatos de citación y depósito. El DOI se añadirá después de publicar una versión en Zenodo.
