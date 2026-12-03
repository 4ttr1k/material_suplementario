# Dependencias críticas en proyectos de software

Aplicación Java para analizar grafos dirigidos de dependencias de proyectos JavaScript y TypeScript mediante DFS, componentes fuertemente conexas con Tarjan y clausura transitiva de Warshall.

El proyecto incorpora un módulo complementario de auditoría AST basado en TypeScript Compiler API para contrastar las dependencias extraídas por ambos procedimientos.

## 1. Tecnologías

- Java (JDK 17 o superior).
- Node.js 18 o superior.
- TypeScript 5.9.3.
- Eclipse o NetBeans.
- PowerShell para la automatización de los experimentos.

## 2. Estructura del repositorio

- `src/`: código fuente de la aplicación Java.
- `examples/`: archivos de ejemplo.
- `ast-audit/`: analizador AST basado en TypeScript Compiler API.
- `scripts/`: automatización de la generación de grafos.
- `resultados/ast/`: resultados de auditoría AST.
- `resultados/java/`: resultados del análisis Java.
- `resultados/concordancia/`: comparación entre ambos procedimientos.
- `run.bat`: ejecución de la aplicación.
- `INSTALAR_AST.bat`: instalación de la dependencia TypeScript.

## 3. Ejecución de la aplicación Java

1. Abra el proyecto en Eclipse o NetBeans.
2. Compruebe que utiliza JDK 17 o superior.
3. Ejecute la clase `pe.utp.dependencias.Main`.

## 4. Instalación y uso del módulo AST

Requisitos: Node.js 18 o superior y conexión a Internet durante la instalación inicial.

1. Ejecute `INSTALAR_AST.bat`.
2. Abra la aplicación Java.
3. Seleccione la opción "Auditoria AST".
4. Seleccione la carpeta raíz del repositorio JavaScript o TypeScript.
5. Consulte los archivos `ast_summary.json` y `ast_imports.csv` generados.

El módulo AST es un proceso auxiliar invocado desde la interfaz Java. No sustituye los algoritmos de análisis de grafos implementados en Java.

## 5. Algoritmos de análisis

- DFS: recorrido y análisis de dependencias dirigidas.
- Tarjan: identificación de componentes fuertemente conexas.
- Warshall: cálculo de la clausura transitiva y alcanzabilidad.

El análisis AST extrae información sintáctica de dependencias; DFS, Tarjan y Warshall continúan ejecutándose en Java.

## 6. Proyectos analizados

El estudio incluye ocho repositorios:

- Express
- Axios
- Redux
- Zustand
- Vue Runtime Core
- Execa
- ESLint
- Webpack

Los resultados Java ajustados contienen 1,504 módulos y 5,117 aristas dirigidas.

## 7. Comparación AST-Java

La comparación se realizó alineando los ámbitos de análisis y normalizando las rutas de origen y destino.

En los ocho repositorios se obtuvieron 5,117 pares coincidentes entre ambos procedimientos, sin pares exclusivos de uno u otro conjunto.

Este resultado representa concordancia entre los extractores dentro del alcance evaluado. No constituye por sí solo una validación de exactitud absoluta frente a todas las dependencias reales de los proyectos.

Los resultados se encuentran en `resultados/concordancia/`.

## 8. Metodología de medición

GraphAnalyzer utiliza 10 ejecuciones de calentamiento y 30 ejecuciones medidas, reportando la mediana.

El tiempo DFS incluye el recorrido para aristas de retorno y Tarjan. Warshall se mide por separado.

El valor `approximateMemoryBytes` representa el payload teórico de la matriz booleana, no el consumo total de memoria del proceso JVM.

## 9. Limitaciones

El analizador AST reconoce declaraciones import/export, import-equals, require() literal e import() literal.

La resolución local utiliza extensiones e index.*. No resuelve aliases de tsconfig, package exports, imports calculados ni todos los mecanismos de bundlers.

La concordancia entre AST y Java debe interpretarse considerando el alcance y las limitaciones de ambos extractores.

## 10. Material suplementario

La carpeta `resultados/` contiene los archivos comprimidos con los resultados de los análisis AST, Java y su comparación.

La carpeta `scripts/` contiene el automatizador PowerShell para generar los grafos Java de los ocho repositorios.

Para reproducir los experimentos se requieren también los repositorios fuente y los commits correspondientes al estudio.
