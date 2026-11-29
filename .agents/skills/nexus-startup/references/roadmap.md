# Roadmap Mermaid de sesión

Aplicar sólo después de `FAST PASS` y antes de mutar producto, índice, Git, DB o sistemas externos.

1. Construir o actualizar un Mermaid orientado a escritorio, conservar `.mmd` y renderizar obligatoriamente PNG; JPG sólo si PNG no está disponible. Entregar la imagen por ruta absoluta como primer artefacto del master. No sustituirla por Mermaid, SVG o texto.
2. Queda autorizada únicamente la escritura del `.mmd` y PNG/JPG en el directorio de artefactos o un temporal seguro fuera de repositorios/worktrees, incluso en modo solo lectura. No autoriza otra escritura.
3. Si el render falla, probar un renderer local sin descargar ni usar red. Si ninguno produce PNG/JPG: `STOP — ROADMAP_IMAGE_RENDER_UNAVAILABLE` antes de implementar.
4. Mostrar carriles verticales lado a lado para chats/expedientes realmente paralelos y el arquitecto coordinando.
5. Agrupar sesiones por etapas. Cada etapa informa cantidad, suma estimada, real acumulado, estimado restante y sesiones obligatorias/condicionales.
6. Cada sesión real ocupa exactamente un nodo con número, concepto, entregable, estado, dependencia y duración `EST` o `REAL`.
7. El checkpoint es atributo de su sesión, nunca nodo/sesión aparte. Colorear sólo la palabra `CHECKPOINT` en amarillo e indicar identificador, identidad y durabilidad; omitirlo si no existe.
8. Formas: rectángulo trabajo, rombo revisión/decisión crítica, hexágono exclusividad/gate, terminación redondeada release/producción.
9. Leyenda obligatoria y textual: verde aprobado; violeta `ESTAMOS ACÁ`; gris pendiente; rojo crítico/exclusivo/FAIL/STOP; azul coordinación; amarillo duración y `CHECKPOINT`.
10. Mostrar esfuerzo agregado por carril y tiempo práctico/camino crítico con simultaneidad. Línea continua para secuencia y discontinua sólo para paralelismo autorizado con aislamiento PASS.
11. Integrar gates seriales DB/migraciones/manifest/PostgreSQL, Git, remoto y producción en la sesión que los consume/libera; nodo propio sólo si es una pausa real ajena a una sesión.
12. No inventar tiempos históricos: usar `N/D`. El gráfico no concede autoridad.
13. Al cierre actualizar la misma imagen con resultado, duración real, acumulados, restante y checkpoint dentro del nodo. No iniciar la sesión siguiente.
