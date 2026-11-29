---
name: nexus-frente
description: Abre o valida manualmente un frente de trabajo Nexus para tops-ordenes desde el origin/main vivo, preservando el árbol principal. Usar únicamente mediante /nexus-frente antes de /nexus-startup.
argument-hint: "[nombre del frente]"
disable-model-invocation: true
user-invocable: true
---

# /nexus-frente · apertura preparatoria

Esta skill prepara el aislamiento Git de un expediente Nexus. No ejecuta el
bootstrap, no interpreta el Master Prompt y no implementa la misión.

## Operación preparatoria previa al Bootstrap

La invocación manual `/nexus-frente $ARGUMENTS` constituye autorización expresa
de Dirección para ejecutar **inmediatamente y únicamente** el procedimiento de
esta skill.

Esta apertura o validación del worktree ocurre antes de constituir la sesión
del expediente. Por lo tanto, para esta invocación exclusiva:

- no autenticar, materializar ni ejecutar el canon de Governance;
- no ejecutar el Bootstrap Entry Point;
- no emitir un Session Boot Report ni solicitar `BOOTSTRAP APPROVED`;
- no leer el Master Prompt ni iniciar `/nexus-startup`;
- detenerse después del reporte terminal de esta skill.

Si el mismo mensaje incluye además `/nexus-startup`, un Master Prompt o trabajo
del expediente, este modo preparatorio no aplica y debe respetarse el ingreso
canónico completo.

## Gate de entrada

Tomar como nombre del frente el contenido completo de `$ARGUMENTS`.

Si falta el nombre, no usar herramientas y responder:

```text
FRONT INPUT GATE: FAIL — NAME_REQUIRED
FRONT: NOT CREATED
STOP — FRONT_NAME_REQUIRED
```

Normalizar el nombre a minúsculas: espacios y guiones bajos pasan a `-`, se
eliminan caracteres distintos de `a-z`, `0-9` y `-`, se colapsan guiones
repetidos y se recortan guiones iniciales/finales. Mostrar el nombre solicitado
y el normalizado antes de mutar. Si queda vacío, detenerse con
`STOP — INVALID_FRONT_NAME`.

## Identidad fija

La identidad es el repositorio, no la máquina: vale igual en la Mac, en un worktree o
en un contenedor de Claude Code on the web.

```text
REPO=martinbattaglia-commits/tops-ordenes        # owner/repo; host literal github.com
ROOT=$(git rev-parse --show-toplevel)            # nunca un path absoluto fijo
DESTINO=${NEXUS_WORKTREES_DIR:-$HOME/NEXUS-WORKTREES}/<nombre>
RAMA=frente/<nombre>
```

Verificar la identidad en una sola llamada, sin red. Los comandos posteriores usan el
`ROOT` que imprime este bloque:

```bash
EXPECTED=martinbattaglia-commits/tops-ordenes
nexus_slug() {  # lee SLUG_IN (URL) → "host owner/repo" en minúsculas; vacío si no hay owner/repo
  u=$SLUG_IN; u=${u%%\#*}; u=${u%%\?*}; u=${u%/}; u=${u%.git}; u=${u%/}
  case $u in
    *://*) a=${u#*://}; p=${a#*/}; [ "$p" = "$a" ] && p=; a=${a%%/*} ;;
    *:*)   a=${u%%:*}; p=${u#*:} ;;
    *)     a=; p=$u ;;
  esac
  a=${a##*@}; h=${a%%:*}; r=${p##*/}; o=${p%/*}; o=${o##*/}
  [ -n "$o" ] && [ -n "$r" ] && [ "${p%/*}" != "$p" ] &&
    printf '%s %s/%s\n' "$h" "$o" "$r" | tr 'A-Z' 'a-z'
}
ROOT=$(git rev-parse --show-toplevel) || ROOT=
LIT=$(git -C "$ROOT" config --get-all remote.origin.url)  # literal, todos los scopes
EFF=$(git -C "$ROOT" remote get-url --all origin)         # efectivo: insteadOf resuelto
NL=$(printf '%s\n' "$LIT" | grep -c .); NE=$(printf '%s\n' "$EFF" | grep -c .)
SLUG_IN=$LIT; L=$(nexus_slug); SLUG_IN=$EFF; E=$(nexus_slug)
echo "ROOT: ${ROOT:-<no resuelto>} · RAMA: $(git -C "$ROOT" branch --show-current)"
echo "ORIGIN literal: [$L] ($NL) · efectivo: [$E] ($NE)"
if [ -n "$ROOT" ] && [ "$NL" = 1 ] && [ "$NE" = 1 ] &&
   [ "$L" = "github.com $EXPECTED" ] && [ -n "$E" ] && [ "${E#* }" = "$EXPECTED" ]
then echo "IDENTIDAD: PASS"; else echo "IDENTIDAD: FAIL"; fi
```

Exigir `IDENTIDAD: PASS`: `ROOT` resuelto; exactamente un valor literal de
`remote.origin.url`, con host `github.com` y owner/repo = `REPO` (https o ssh, con o sin
`.git`); y exactamente un URL efectivo —el destino real del `fetch`, con `insteadOf`
resuelto— cuyo owner/repo sea `REPO` en cualquier host, porque el proxy de GitHub del
entorno web puede reescribirlo. La comparación ignora mayúsculas, `.git` y la barra
final. No imprimir las URL crudas: pueden contener credenciales. Ante `IDENTIDAD: FAIL`:

```text
STOP — ROOT_ORIGIN_MISMATCH
```

### Modo según la rama actual de `ROOT`

- Rama `claude/*` → **validación en sitio**. El entorno ya aísla el checkout (Claude Code
  on the web, donde el push sólo se admite sobre la rama de la sesión, o un worktree de
  Claude Code). No crear worktree ni rama: `DESTINO=ROOT` y `RAMA=<rama actual>`; el
  nombre del frente queda como etiqueta del expediente. Seguir §3 bis en lugar de §§3–4.
- Cualquier otra rama → **creación o reapertura** en `DESTINO`/`RAMA` (§§3–4).

El modo amplía los entornos aceptados, no los permisos de escritura: en ambos casos esta
skill sólo autoriza el `fetch` y la creación o validación del frente.

## Reglas inviolables

1. No leer, editar, limpiar, restaurar ni desarrollar sobre el working tree de
   `ROOT`. Allí sólo se permiten los comandos `git -C ROOT` necesarios para
   medir identidad/estado, hacer `fetch origin` y administrar el nuevo worktree.
   En validación en sitio esta regla rige durante la skill; el trabajo posterior
   ocurre en `DESTINO=ROOT` conforme a la regla 3.
2. Preservar cualquier cambio preexistente en `ROOT`, sea tracked o untracked.
   Nunca ejecutar `checkout`, `switch`, `reset`, `restore`, `stash`, `clean`,
   `rebase`, `merge`, `pull`, `prune` ni eliminación de archivos o ramas.
3. Todo trabajo posterior del expediente debe usar rutas absolutas dentro de
   `DESTINO` o ejecutar cada comando con `workdir=DESTINO`.
4. Esta skill sólo autoriza el `fetch` y la creación o validación del frente.
   No autoriza implementación, commit, push, PR, merge, migración, deploy,
   producción ni baja del frente.
5. No ejecutar `/nexus-startup` automáticamente. El Master Prompt completo debe
   llegar junto con su invocación en un mensaje posterior de Dirección.

## Procedimiento

### 1. Congelar el árbol principal

Antes de mutar metadatos Git, registrar:

- raíz y common dir;
- branch y HEAD;
- estado completo staged, unstaged y untracked;
- fingerprint determinista de ese estado;
- worktrees y ramas existentes relevantes;
- locks y operaciones Git activas.

Un árbol principal sucio y estable no es motivo para limpiarlo ni modificarlo.
Un `index.lock`, una operación Git activa o una colisión relevante exige:

```text
STOP — SHARED_GIT_LOCK_DETECTED
```

No borrar ni reparar locks desde esta skill.

### 2. Resolver el main remoto vivo

Ejecutar exclusivamente (el refspec explícito trae sólo `main` a `origin/main`: funciona
también en clones de una sola rama e impide que un refspec configurado escriba otra ref
en `origin/main`):

```bash
git -C "$ROOT" fetch origin '+refs/heads/main:refs/remotes/origin/main'
git -C "$ROOT" rev-parse --verify 'refs/remotes/origin/main^{commit}'
git -C "$ROOT" log --oneline -1 origin/main
```

Congelar el SHA completo de `origin/main` como `BASE_SHA`. No basar el frente
en `main` local, en una conversación previa ni en un SHA histórico.

### 3. Resolver colisiones

Sólo en modo creación o reapertura.

Medir por separado la existencia de `DESTINO`, `RAMA` y su registro en
`git worktree list --porcelain`.

- Si no existen `DESTINO` ni `RAMA`, continuar con la creación.
- Si `DESTINO` ya existe, aceptar únicamente que sea un worktree registrado del
  mismo repositorio, use exactamente `RAMA` y esté limpio. No actualizarlo,
  resetearlo ni cambiar su base; reportar HEAD, tree, upstream y divergencia y
  continuar dentro de él como reapertura del mismo frente.
- Si existe `RAMA` pero no el worktree exacto, emitir
  `STOP — FRONT_BRANCH_TAKEN`.
- Si `DESTINO` pertenece a otra rama/repositorio, no está registrado o está
  sucio, emitir `STOP — WORKTREE_NAME_TAKEN` con la evidencia medida.

Nunca mover, reutilizar, sobrescribir o borrar otro frente.

### 3 bis. Validación en sitio (rama `claude/*`)

No ejecutar §§3–4 ni crear rama o worktree. Exigir que el status staged, unstaged y
untracked de `ROOT` esté vacío; si no, emitir `STOP — FRONT_TREE_DIRTY` sin limpiar.
Reportar HEAD, tree, upstream y divergencia contra `BASE_SHA`
(`git -C "$ROOT" rev-list --left-right --count origin/main...HEAD`). No actualizar,
resetear, rebasear ni cambiar la base. Continuar con §5.

### 4. Crear el frente nuevo

Para un destino y rama libres, ejecutar:

```bash
git -C "$ROOT" worktree add --track \
  -b "frente/<nombre>" \
  "$DESTINO" \
  origin/main
```

Verificar inmediatamente que:

- la rama sea exactamente `frente/<nombre>`;
- `HEAD` sea exactamente `BASE_SHA`;
- el upstream sea `origin/main`;
- el status staged, unstaged y untracked esté vacío;
- el worktree esté registrado en la ruta exacta.

Si falla cualquier comprobación, detenerse sin limpiar, resetear ni borrar lo
creado y emitir `STOP — FRONT_IDENTITY_INVALID`.

### 5. Comprobar invariancia del árbol principal

Repetir la medición de `ROOT`. Su branch, HEAD y fingerprint del working tree
deben coincidir exactamente con el snapshot previo. La aparición del registro
normal del nuevo worktree en el common dir no es drift del working tree.

Ante cambio del working tree principal:

```text
STOP — MAIN_TREE_DRIFT_DETECTED
```

No intentar repararlo.

## Reporte terminal

Cuando el frente quede listo, informar:

```text
FRENTE ABIERTO
  worktree  <DESTINO>
  rama      frente/<nombre>
  base      <BASE_SHA> · <título>
  árbol     limpio
  upstream  origin/main
  main      preservado e invariante
```

En validación en sitio:

```text
FRENTE ABIERTO
  modo      validación en sitio (rama claude/*; sin worktree nuevo)
  worktree  <ROOT>
  rama      <rama claude/* actual>
  etiqueta  <nombre>
  base      <BASE_SHA> · <título>  (origin/main vivo)
  HEAD      <sha> · divergencia <ahead>/<behind> vs origin/main
  árbol     limpio e invariante (sólo se actualizó origin/main)
```

El frente está abierto. Invocá ahora /nexus-startup y pegá o adjuntá el
Master Prompt completo del expediente en ese mismo mensaje.

Terminar ahí. Esta skill nunca elimina el worktree ni la rama. La baja requiere
una autorización posterior, separada y explícita.
