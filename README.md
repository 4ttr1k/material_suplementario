# Dependencias críticas en proyectos de software

Aplicación Java para analizar grafos dirigidos de dependencias JavaScript/TypeScript mediante DFS, Tarjan y Warshall. Incluye auditoría AST complementaria con TypeScript Compiler API.

## Requisitos
- JDK 17 o superior (el benchmark Java del manuscrito se ejecutó con JDK 24).
- Node.js 18 o superior; TypeScript 5.9.3.
- Eclipse, NetBeans u otro IDE Java.
- Internet durante la instalación inicial de TypeScript.

## Estructura
- `src/`: código fuente Java.
- `examples/`: ejemplos.
- `ast-audit/`: auditoría AST.
- `resultados/ast/`: resultados AST.
- `resultados/java/`: resultados Java.
- `resultados/concordancia/`: comparación AST-Java.
- `repositorios_fuente/`: copias de los ocho proyectos analizados.
- `scripts/`: automatización.
- `INSTALAR_AST.bat`: instala TypeScript.
- `run.bat`: lanzador de Windows.
- `FUENTES.md`: enlaces y commits de los repositorios originales.

## Ejecutar la aplicación
Abra el proyecto en Eclipse o NetBeans y ejecute `pe.utp.dependencias.Main` como Java Application. En Windows también puede utilizar `run.bat`.

## Auditoría AST desde Java
1. Ejecute `INSTALAR_AST.bat` una vez.
2. Abra la aplicación Java.
3. Pulse **Auditoría AST**.
4. Seleccione la raíz del repositorio JavaScript/TypeScript.
5. Consulte `ast-results/ast_summary.json` y `ast-results/ast_imports.csv` dentro de la carpeta seleccionada.

El AST recorre los archivos JS/TS bajo la raíz seleccionada y excluye `node_modules`, `.git`, `dist`, `coverage`, carpetas de pruebas, `.d.ts` y archivos `.test`/`.spec`. Reconoce import/export, import-equals, `require()` literal e `import()` literal. No resuelve aliases de `tsconfig`, `package exports` ni imports calculados.

## Benchmark de los ocho proyectos
Compile el proyecto y ejecute:

```bash
java -Xms512m -Xmx4g -cp bin pe.utp.dependencias.BenchmarkRunner RUTA_A_REPOS
```

La ruta debe contener las carpetas `express`, `axios`, `redux`, `zustand`, `core`, `execa`, `eslint` y `webpack` con los commits fijados en `FUENTES.md`. El benchmark imprime una línea CSV por proyecto.

## Alcances
- **Auditoría AST:** raíz del repositorio, aplicando las exclusiones anteriores.
- **Grafo Java del estudio:** directorio de código delimitado por proyecto (`lib/`, `src/` o `packages/runtime-core/src/`).

Los conteos AST y Java solo deben compararse tras alinear el ámbito y normalizar las rutas. La concordancia AST-Java es acuerdo entre extractores dentro del alcance evaluado; no demuestra exactitud absoluta.

## Algoritmos y medición
DFS detecta aristas de retorno; Tarjan identifica componentes fuertemente conexas; Warshall calcula la clausura transitiva.

El benchmark Java usa 10 calentamientos y 30 mediciones y reporta medianas. El tiempo DFS incluye el recorrido DFS para aristas de retorno y Tarjan para identificar los vértices pertenecientes a componentes cíclicas. Warshall se mide por separado.

El payload teórico de la matriz y los bytes asignados durante Warshall no equivalen al consumo total ni al pico de memoria JVM/RSS.

El manuscrito describe el benchmark Java como ejecutado en Windows con JDK 24. El benchmark separado de Madge y dependency-cruiser se describe con Node.js v22.23.5 en Windows x64, cinco repeticiones y medianas. Incluye el inicio de Node.js y no es directamente comparable con el benchmark Java.

## Repositorios fuente
Se incluyen los ocho proyectos utilizados en el estudio dentro de `repositorios_fuente/`. Sus versiones están identificadas mediante los commits SHA documentados en `FUENTES.md`.

## Resultados
El estudio incluye Express, Axios, Redux, Zustand, Vue Runtime Core, Execa, ESLint y Webpack: 1,504 módulos y 5,117 aristas Java en total. Los resultados disponibles se encuentran en `resultados/`.

## Limitaciones
El extractor Java es léxico, no un parser completo. El AST tampoco resuelve todos los mecanismos de dependencias. La alcanzabilidad estática no demuestra que un cambio cause fallos ni que un módulo inaccesible sea código muerto.
