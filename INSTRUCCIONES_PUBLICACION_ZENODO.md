# Publicación final en GitHub y Zenodo

## Antes de publicar
1. Integrar los archivos de este paquete en la raíz del repositorio `4ttr1k/material_suplementario` y conservar los ocho repositorios fuente con sus licencias originales.
2. Confirmar que `README.md`, `VALIDACION.txt`, `LICENSE`, `CITATION.cff`, `.zenodo.json`, `THIRD_PARTY_NOTICES.md` y `suplementos/Material_suplementario_validado_actualizado.zip` estén en la rama definitiva.
3. Revisar el diff y confirmar que la Tabla 7 del manuscrito usa las cifras alineadas de dependency-cruiser: Zustand 15 nodos/21 aristas y ESLint 389 nodos/664 aristas, con Jaccard 1.000 en ambos casos.
4. Crear una etiqueta de versión (por ejemplo `v1.0.0`) solo después de que el repositorio contenga todos los archivos finales.

## Zenodo
1. Iniciar sesión en Zenodo con la cuenta de quien administra el repositorio.
2. Si se usa la integración GitHub, habilitar el repositorio `4ttr1k/material_suplementario` en la configuración de GitHub de Zenodo y publicar una nueva release desde GitHub.
3. Si se usa carga manual, subir el ZIP final del repositorio/material suplementario y copiar los metadatos de `.zenodo.json` en el formulario de Zenodo.
4. Revisar autores, afiliación, licencia, descripción y versión. No escribir un DOI manualmente: Zenodo lo asigna al publicar.
5. Publicar y copiar el DOI generado. Después, actualizar el Data Availability Statement del manuscrito con el DOI de la versión archivada y el commit GitHub definitivo.

## Importante
Este paquete deja preparados los archivos y metadatos, pero no afirma que exista un DOI. La publicación final requiere la sesión autenticada del titular en GitHub/Zenodo y la confirmación de publicación.
