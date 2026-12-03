INTEGRACION DE AUDITORIA AST EN LA APLICACION JAVA

REQUISITOS
- JDK 17 o superior.
- Node.js 18 o superior.
- Conexion a Internet solo durante la primera instalacion de TypeScript.

INSTALACION
1. Descomprima el proyecto completo.
2. Ejecute INSTALAR_AST.bat una vez. Instala TypeScript 5.9.3 en ast-audit/node_modules.
3. Abra el proyecto Java en Eclipse o NetBeans.
4. Ejecute pe.utp.dependencias.Main.

USO
1. Pulse el nuevo boton "Auditoria AST".
2. Seleccione la carpeta raiz de un repositorio JavaScript/TypeScript.
3. El programa invoca TypeScript Compiler API y guarda los resultados en una carpeta ast-results dentro del repositorio seleccionado.
4. Se generan ast_summary.json y ast_imports.csv.

IMPORTANTE
- El modulo AST es un proceso auxiliar Node.js invocado desde la misma interfaz Java; no es una segunda aplicacion con interfaz propia.
- El analizador AST inventaría import/export, import-equals, require() literal e import() literal.
- La resolucion local utiliza extensiones e index.*. No resuelve aliases de tsconfig, package exports, imports calculados ni todos los mecanismos de bundlers.
- Esta implementacion es una auditoria AST integrada; no debe confundirse con la salida original del escaner Java. La comparacion AST-Java debe realizarse sobre el mismo directorio y alcance antes de interpretar diferencias.
- La auditoria AST no ejecuta DFS, Tarjan ni Warshall. Esos algoritmos permanecen en Java.
- Se corrigio el texto de la interfaz para reflejar el protocolo real de 10 calentamientos y 30 mediciones, que ya utiliza GraphAnalyzer.
