# Concordancia AST–Java

Fuente: libro `Concordancia_AST_Java.xlsx`, hoja `Resumen`.

Tras restringir ambos extractores al mismo directorio analizado y normalizar las rutas:
- Aristas Java: 5,117.
- Aristas AST coincidentes: 5,117.
- Aristas Java sin correspondencia AST: 0.
- Precisión, recall y F1 dentro del alcance compartido: 1.000.

Las aristas AST fuera del alcance configurado no se cuentan como discrepancias del grafo Java. El total AST bruto incluye dependencias de archivos fuera de la selección Java, entre ellas JSON y otros archivos no incluidos en el alcance.

Esta concordancia mide acuerdo entre dos extractores bajo el mismo alcance y reglas de resolución. No constituye una validación contra una verdad-terreno manual ni demuestra exactitud absoluta.
