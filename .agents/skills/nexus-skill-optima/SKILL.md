---
name: nexus-skill-optima
description: Encuadre exprés de un brief o Master Prompt Nexus (menos de dos minutos) - propone y verifica read-only un nombre inequívoco de frente, entrega un encabezado de gobierno para pegar arriba del Master de Dirección y la secuencia de activación con nexus-frente, nexus-startup y, sólo con autorización expresa, full-push-autonomo. Usar mediante invocación explícita /nexus-skill-optima; no crea el frente ni ejecuta el expediente.
argument-hint: "[brief o Master Prompt Nexus completo]"
disable-model-invocation: true
user-invocable: true
---

# Nexus Skill Óptima

<BRIEF>
$ARGUMENTS
</BRIEF>

## Contrato de tiempo (vinculante)

La respuesta completa debe estar entregada en menos de 120 segundos de pared. Para cumplirlo:

- **Una única llamada de herramienta:** el script de §Preflight. Ninguna otra: no leer
  archivos ni referencias, no buscar en el repositorio, no subagentes, no navegador.
- **Sin análisis previo del brief** más allá de los seis datos de §Decisión. No planificar,
  no reescribir el Master, no evaluar la matriz capítulo por capítulo.
- **Salida total de 45 líneas como máximo**, con el formato fijo de §Salida y nada más.
- Si el script falla o no responde, no reintentar: emitir la variante parcial y seguir.

## Qué hace y qué no

Óptima prepara la activación: nombre de frente verificado, encabezado de gobierno y
secuencia de comandos. No crea ramas ni worktrees, no reserva el nombre, no modifica
archivos del producto, no carga Governance ni el Bootstrap Entry Point, no implementa la
misión y no ejecuta `/nexus-frente`, `/nexus-startup` ni `/full-push-autonomo`, aunque el
brief los mencione. Nunca reproduce el brief en la salida.

## Gate 0

Si `<BRIEF>` está vacío, es sólo un título o placeholder, o anuncia un Master sin
incluirlo, responder únicamente:

```text
BRIEF INPUT GATE: FAIL — EMPTY_OR_TRUNCATED
MASTER: NOT GENERATED · FRONT NAME: NOT GENERATED
STOP — BRIEF_REQUIRED
```

Si `<BRIEF>` comienza con una línea de comando (`/nexus-startup`, `/nexus-frente …`,
`/full-push-autonomo`), descartarla y anotar `Encabezado de activación descartado` en el
ENCABEZADO. No ejecutarla.

## Decisión (seis datos, extraídos del brief sin deliberar)

1. **MODO.** `ENCUADRE` si el brief trae criterios de aceptación o pruebas. Si no, `MÍNIMO`.
2. **INTENSIDAD.** `CRÍTICO` si toca datos, migraciones, producción, circuito fiscal o
   financiero, seguridad o identidad. `COMPLEJO` si cruza varios módulos. `ESTÁNDAR` si es
   un módulo. `LIGERO` si es consulta o documento.
3. **FULL PUSH.** `HABILITADO — etapas: <lista>` sólo si el brief autoriza literalmente
   commit, push, PR, merge, migración o deploy y enumera las etapas. En cualquier otro caso
   `NO HABILITADO`.
4. **AUTORIDADES RESERVADAS.** De la lista fija `commit, push, PR, merge, aplicación de
   migraciones, deploy, escritura en producción, llamadas externas mutantes`, todas menos
   las que el brief concede literalmente.
5. **PENDIENTES DE DIRECCIÓN.** Sólo datos cuya ausencia bloquea una acción concreta:
   credenciales, entorno, decisión de negocio sin definir. Máximo tres, una línea cada uno.
6. **EXCEPCIONES A LA MATRIZ 00–34.** Elegir únicamente de esta lista fija; el resto
   `APLICA`:
   - `07–10 memoria externa → NO APLICA` si el brief no autoriza escrituras fuera del producto;
   - `12–15 workers → APLICA ADAPTADO: coordinador único` si la tarea no exige delegación;
   - `19–20 commit/push/PR → PENDIENTE DE DIRECCIÓN` si no fueron concedidos;
   - `21–22 base/producción → PENDIENTE DE DIRECCIÓN, STOP BEFORE MUTATION` si no fueron concedidos.

Topología, una frase fija según intensidad:

- `LIGERO`/`ESTÁNDAR`: coordinador único serial; sin workers.
- `COMPLEJO`: coordinador único serial dueño de toda mutación; análisis read-only en
  paralelo sólo si ahorra tiempo real; integración y pruebas en serie.
- `CRÍTICO`: igual que COMPLEJO, más gates fail-closed y C4 independiente read-only sobre
  identidad congelada (HEAD y tree).

Razonamiento recomendado: `LIGERO` económico; `ESTÁNDAR` alto; `COMPLEJO` y `CRÍTICO`
máximo. No nombrar modelos.

## Nombre del frente

Proponer `<dominio>-<accion>-<objeto>` con palabras del brief, en minúsculas y sin acentos
(el script agrega la fecha y la secuencia). Sin secretos, correos, datos sensibles ni
nombres de personas. Prohibidos los genéricos (`hotfix`, `remediacion`, `nexus`, `prueba`,
`cambios`, `nuevo-frente`). Ejemplo: `wms-trazabilidad-unidades`.

## Preflight (única llamada de herramienta)

```bash
bash "$(git rev-parse --show-toplevel)/.claude/skills/nexus-skill-optima/scripts/preflight-nombre.sh" <dominio-accion-objeto>
```

Timeout 20 s. El script es de sólo lectura: normaliza el nombre como `/nexus-frente`, agrega
la fecha, verifica la identidad de origin y devuelve la primera secuencia `-nnn` libre en
destino, rama local, worktree, remota en caché y remota viva. Leer sólo dos líneas:

- `NOMBRE: <nombre>` → es el nombre a usar tal cual.
- `RESULTADO: LIBRE` → aviso verificado. `RESULTADO: PARCIAL — <motivo>` → aviso parcial con
  ese motivo. `SIN_NOMBRE_LIBRE` → proponer un objeto más específico y correr el script una
  segunda y última vez.

Si el script imprime `NOTA: rama claude/*`, repetirla en la secuencia de uso.

## Salida (formato fijo, 45 líneas como máximo)

Primer contenido visible, sin texto previo:

> 🟧 **NOMBRE DE FRENTE RECOMENDADO Y VERIFICADO**
> `<NOMBRE>`
>
> **Estado:** `DISPONIBLE EN EL ESTADO VIVO VERIFICADO` · **Reserva definitiva:** `PENDIENTE DE NEXUS-FRENTE`
> **Próximo comando:** `/nexus-frente <NOMBRE>`

Variante parcial: título `NOMBRE DE FRENTE PROPUESTO — VERIFICACIÓN PARCIAL`, estado
`FRONT NAME VERIFICATION: PARTIAL — <motivo>`.

Después, un único bloque copiable:

```text
ENCABEZADO NEXUS — pegar arriba del texto original de Dirección
FRENTE REQUERIDO: <NOMBRE>
MODO: ENCUADRE | MÍNIMO
INTENSIDAD: <nivel> · razonamiento <económico|alto|máximo>
TOPOLOGY VERDICT: <frase fija de la intensidad>
FULL PUSH: NO HABILITADO | HABILITADO — etapas: <lista>
AUTORIDADES RESERVADAS: <lista>
PENDIENTES DE DIRECCIÓN: <ninguno | hasta tres líneas>
MATRIZ 00–34: aplica íntegra, salvo: <excepciones elegidas, una por línea>
AJUSTES AL TEXTO DE DIRECCIÓN: <ninguno | hasta tres, una línea cada uno, sólo defectos reales: contradicción, autoridad ausente, criterio de aceptación faltante>
MASTER FINAL = este ENCABEZADO + texto original de Dirección sin cambios.
```

En `MODO MÍNIMO` (brief sin criterios de aceptación), agregar dentro del mismo bloque, antes
de `MASTER FINAL`, una sección `MISIÓN` de hasta doce líneas: objetivo verificable, alcance,
fuera de alcance, invariantes, criterios de aceptación y criterio terminal, redactados con
los datos del brief. Lo que falte queda `PENDIENTE DE DIRECCIÓN`, nunca inventado. En ese
modo, `MASTER FINAL = ENCABEZADO + MISIÓN`.

Cierre, tres líneas:

1. `/nexus-frente <NOMBRE>` y esperar `FRENTE ABIERTO` (más la `NOTA` del script si apareció).
2. Dentro del worktree del frente: `/nexus-startup` seguido del MASTER FINAL.
3. `MODALIDAD COMBINADA` (`/nexus-startup` + `/full-push-autonomo` con el mismo Master) sólo
   si FULL PUSH quedó HABILITADO; si no, `NO HABILITADA — REQUIERE AUTORIZACIÓN EXPRESA DE DIRECCIÓN`.

## Normas que no cambian

Un PASS técnico no concede autoridad. La matriz `00–34` nunca amplía las facultades del
brief. Propuesta no es reserva: `/nexus-frente` revalida antes de crear rama y worktree.
Governance se carga después, dentro del frente, cuando Dirección invoque `/nexus-startup`.
La referencia `references/master-mega-modelo-34.md` es documentación para humanos y no se
lee en tiempo de ejecución.
