#!/usr/bin/env bash
# preflight-nombre.sh — comprobación read-only del nombre de frente para /nexus-skill-optima.
#
# Uso:  preflight-nombre.sh <dominio-accion-objeto[-yyyymmdd[-nnn]]>
#
# Normaliza el nombre igual que /nexus-frente, agrega la fecha de hoy si falta, verifica la
# identidad del repositorio y busca la primera secuencia -nnn libre en las cinco superficies
# (destino, rama local, worktree, remota en caché, remota viva) con una sola consulta a
# origin. No muta nada: no fetch, no checkout, no worktree add, no crea refs ni archivos.
# Portable a macOS y Linux (bash 3.2+, herramientas POSIX, git >= 2.22).
#
# Salida clave para la skill:  NOMBRE: <nombre>   y   RESULTADO: LIBRE | PARCIAL — <motivo> | SIN_NOMBRE_LIBRE
set -u

EXPECTED='martinbattaglia-commits/tops-ordenes'
RAW=${1:-}
if [ -z "$RAW" ]; then
  echo "USO: preflight-nombre.sh <dominio-accion-objeto>"
  echo "RESULTADO: ERROR_SIN_NOMBRE"
  exit 2
fi

# --- normalización idéntica a /nexus-frente, con transliteración previa de acentos ---------
norm() {
  printf '%s' "$1" \
    | sed -e 's/á/a/g; s/é/e/g; s/í/i/g; s/ó/o/g; s/ú/u/g; s/ü/u/g; s/ñ/n/g' \
          -e 's/Á/A/g; s/É/E/g; s/Í/I/g; s/Ó/O/g; s/Ú/U/g; s/Ü/U/g; s/Ñ/N/g' \
    | tr '[:upper:]' '[:lower:]' \
    | sed -e 's/[ _]/-/g' -e 's/[^a-z0-9-]//g' -e 's/-\{2,\}/-/g' -e 's/^-//' -e 's/-$//'
}

BASE=$(norm "$RAW")
if [ -z "$BASE" ]; then
  echo "RESULTADO: ERROR_NOMBRE_VACIO"
  exit 2
fi

# Separar secuencia -nnn si vino incluida; exigir fecha -yyyymmdd (se agrega la de hoy si falta).
case $BASE in
  *-[0-9][0-9][0-9]) STEM=${BASE%-[0-9][0-9][0-9]}; SEQ=${BASE##*-} ;;
  *)                 STEM=$BASE; SEQ=001 ;;
esac
case $STEM in
  *-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) ;;
  *) STEM="$STEM-$(date +%Y%m%d)" ;;
esac

# --- identidad del repositorio (misma función que el gate portable de las skills Nexus) -----
nexus_slug() {  # URL → "host owner/repo" en minúsculas; vacío si no hay owner/repo
  u=$1; u=${u%%\#*}; u=${u%%\?*}; u=${u%/}; u=${u%.git}; u=${u%/}
  case $u in
    *://*) a=${u#*://}; p=${a#*/}; [ "$p" = "$a" ] && p=; a=${a%%/*} ;;
    *:*)   a=${u%%:*}; p=${u#*:} ;;
    *)     a=; p=$u ;;
  esac
  a=${a##*@}; h=${a%%:*}; r=${p##*/}; o=${p%/*}; o=${o##*/}
  [ -n "$o" ] && [ -n "$r" ] && [ "${p%/*}" != "$p" ] &&
    printf '%s %s/%s\n' "$h" "$o" "$r" | tr 'A-Z' 'a-z'
}

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || ROOT=
if [ -z "$ROOT" ]; then
  echo "ROOT: <no resuelto>"
  echo "IDENTIDAD: FAIL"
  echo "RESULTADO: PARCIAL — ROOT_NO_RESUELTO"
  exit 1
fi
RAMA=$(git -C "$ROOT" branch --show-current 2>/dev/null)
LIT=$(git -C "$ROOT" config --get-all remote.origin.url 2>/dev/null)
EFF=$(git -C "$ROOT" remote get-url --all origin 2>/dev/null)
NL=$(printf '%s\n' "$LIT" | grep -c .)
NE=$(printf '%s\n' "$EFF" | grep -c .)
L=$(nexus_slug "$LIT")
E=$(nexus_slug "$EFF")
ID=FAIL
if [ "$NL" = 1 ] && [ "$NE" = 1 ] && [ "$L" = "github.com $EXPECTED" ] && [ -n "$E" ] && [ "${E#* }" = "$EXPECTED" ]; then
  ID=PASS
fi
echo "ROOT: $ROOT · RAMA: ${RAMA:-<detached>}"
echo "ORIGIN literal: [$L] ($NL) · efectivo: [$E] ($NE)"
echo "IDENTIDAD: $ID"

# --- superficies ---------------------------------------------------------------------------
DEST=${NEXUS_WORKTREES_DIR:-${NEXUS_WORKTREES:-$HOME/NEXUS-WORKTREES}}
REMOTE_OK=1
REMOTE_LIST=$(GIT_TERMINAL_PROMPT=0 git -C "$ROOT" ls-remote --heads origin "frente/$STEM-*" 2>/dev/null) || REMOTE_OK=0
WORKTREES=$(git -C "$ROOT" worktree list --porcelain 2>/dev/null)

i=$((10#$SEQ))
tries=0
CHOSEN=
while [ $tries -lt 20 ]; do
  n=$(printf '%s-%03d' "$STEM" "$i")
  busy=
  [ -e "$DEST/$n" ] && busy="$busy destino"
  git -C "$ROOT" show-ref --verify --quiet "refs/heads/frente/$n" && busy="$busy rama-local"
  printf '%s\n' "$WORKTREES" | grep -qx "branch refs/heads/frente/$n" && busy="$busy worktree"
  git -C "$ROOT" show-ref --verify --quiet "refs/remotes/origin/frente/$n" && busy="$busy remota-cache"
  if [ $REMOTE_OK = 1 ] && printf '%s\n' "$REMOTE_LIST" | grep -q "refs/heads/frente/$n\$"; then
    busy="$busy remota-viva"
  fi
  if [ -z "$busy" ]; then
    CHOSEN=$n
    break
  fi
  echo "OCUPADO frente/$n:$busy"
  i=$((i+1))
  tries=$((tries+1))
done

if [ -z "$CHOSEN" ]; then
  echo "RESULTADO: SIN_NOMBRE_LIBRE"
  exit 1
fi

echo "NOMBRE: $CHOSEN"
echo "DESTINO: $DEST/$CHOSEN"
echo "RAMA FRENTE: frente/$CHOSEN"
case $RAMA in
  claude/*) echo "NOTA: rama claude/* → /nexus-frente valida este checkout en sitio, sin crear frente/$CHOSEN" ;;
esac
if [ "$ID" != PASS ]; then
  echo "RESULTADO: PARCIAL — ROOT_ORIGIN_MISMATCH"
  exit 1
fi
if [ $REMOTE_OK != 1 ]; then
  echo "RESULTADO: PARCIAL — ORIGIN_NO_CONSULTABLE"
  exit 1
fi
echo "RESULTADO: LIBRE"
exit 0
