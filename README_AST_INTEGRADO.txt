INTEGRACION DE AUDITORIA AST EN LA APLICACION JAVA

REQUISITOS
- JDK 17 o superior.
- Node.js 18 o superior.
- Conexion a Internet durante la primera instalacion de TypeScript.

INSTALACION
1. Descomprima el proyecto completo.
2. Ejecute INSTALAR_AST.bat una vez.
3. Abra el proyecto Java en Eclipse o NetBeans.
4. Ejecute pe.utp.dependencias.Main.

USO
1. Pulse el boton "Auditoria AST".
2. Seleccione la carpeta raiz de un repositorio JavaScript o TypeScript.
3. El programa invoca TypeScript Compiler API.
4. Los resultados se guardan en ast-results dentro del repositorio seleccionado.
5. Se generan ast_summary.json y ast_imports.csv.

ALCANCE Y LIMITACIONES
- El modulo AST es un proceso auxiliar Node.js invocado desde la interfaz Java.
- Analiza declaraciones import/export, import-equals, require() literal e import() literal.
- La resolucion local utiliza extensiones e index.*.
- No resuelve aliases de tsconfig, package exports, imports calculados ni todos los mecanismos de bundlers.
- La auditoria AST no ejecuta DFS, Tarjan ni Warshall. Estos algoritmos permanecen en Java.
- La comparacion AST-Java debe realizarse sobre el mismo directorio y alcance.
- La concordancia entre ambos extractores no demuestra por si sola una exactitud absoluta.
- GraphAnalyzer utiliza 10 ejecuciones de calentamiento y 30 mediciones.

