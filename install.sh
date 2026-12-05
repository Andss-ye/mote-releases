#!/bin/sh
# Instala la última versión de Mote.
#
# macOS: copia Mote.app a /Applications (o ~/Applications si no se puede escribir ahí).
# Descarga con curl, que no marca el archivo con cuarentena: macOS no lo trata como una descarga de navegador
# y no muestra el aviso de «Apple no pudo verificar…» de las apps sin notarizar.
# MOTE_DEST cambia el destino y MOTE_NO_OPEN=1 evita abrir la app (pruebas).
#
# Linux: baja la release linux-v* más nueva, verifica su SHA-256 e instala sin root en ~/.local/opt/mote.
# Si `mote doctor` pasa, activa el inicio de sesión y arranca Mote.
# MOTE_VERSION=0.1.0 fija la versión y MOTE_NO_START=1 solo instala.
set -eu

REPO=Andss-ye/mote-releases

install_macos() {
  [ "$(uname -m)" = arm64 ] || { echo "Mote solo funciona en Macs con Apple Silicon." >&2; exit 1; }

  TMP=$(mktemp -d)
  MNT=$TMP/mnt
  trap 'hdiutil detach -quiet "$MNT" 2>/dev/null || true; rm -rf "$TMP"' EXIT INT TERM

  echo "Descargando Mote…"
  curl -fL --progress-bar -o "$TMP/Mote.dmg" https://github.com/$REPO/releases/latest/download/Mote.dmg
  mkdir "$MNT"
  hdiutil attach -quiet -nobrowse -readonly -mountpoint "$MNT" "$TMP/Mote.dmg" </dev/null

  min=$(/usr/libexec/PlistBuddy -c "Print :LSMinimumSystemVersion" "$MNT/Mote.app/Contents/Info.plist")
  if [ "$(printf '%s\n%s\n' "$min" "$(sw_vers -productVersion)" | sort -V | head -n 1)" != "$min" ]; then
    echo "Mote necesita macOS $min o posterior." >&2
    exit 1
  fi

  DEST=${MOTE_DEST:-/Applications}
  if [ ! -w "$DEST" ]; then
    DEST=$HOME/Applications
    mkdir -p "$DEST"
  fi

  pkill -x Mote 2>/dev/null || true
  rm -rf "$DEST/Mote.app"
  ditto "$MNT/Mote.app" "$DEST/Mote.app"
  xattr -dr com.apple.quarantine "$DEST/Mote.app" 2>/dev/null || true
  echo "Mote instalada en $DEST"
  guide_macos
  [ "${MOTE_NO_OPEN:-}" = 1 ] || open "$DEST/Mote.app"
}

# Qué hace Mote en macOS y con qué atajo: la contraparte de guide.txt del paquete de Linux.
guide_macos() {
  cat <<'EOF'

Qué hace Mote y cómo usarlo:

  Ponerle fecha a una descarga
    Cuando llega un archivo nuevo a Descargas aparece una isla arriba de la
    pantalla. Elige cuánto tiempo lo quieres; al vencer, va a la Papelera.
      ⌃⌥1        Expira en 1 hora
      ⌃⌥2        Expira en 1 día
      ⌃⌥3        Expira en 1 semana
      ⌃⌥T        «Otro…»: escribe el plazo y Enter
    En «Otro…» el plazo es un número entero y una unidad: m minutos,
    h horas, d días, w semanas, mo meses (de 30 días). Por ejemplo 30m, 2h,
    3d o 1mo. Si está mal escrito no se guarda; Esc cancela.
      ⌃⌥H        Ayuda: pausa la cuenta atrás y muestra estas órdenes
    También puedes hacer clic en las pastillas de la isla. Si no eliges nada
    en 8 segundos, la isla se cierra y el archivo se queda sin fecha: Mote
    nunca borra un archivo al que no le pusiste fecha.

  Aceptar el plazo sugerido
    Mote aprende el plazo que sueles elegir para cada tipo de archivo y te
    lo propone en la isla.
      ⌃⌥Y        Sí: usa el plazo sugerido
      ⌃⌥N        No: elige otro plazo

  Ver lo que va a expirar
    Abre Mote otra vez (desde Spotlight o Aplicaciones) para ver cuánto
    liberaste esta semana y qué archivos van a expirar. «Conservar» le quita
    la fecha a un archivo para que nunca se borre.

  Recuperar un archivo
    Todo lo que Mote borra va a la Papelera; restáuralo desde ahí.

  Ajustes (icono de Mote en la barra de menús)
    «Sugerir plazo»            activa o desactiva las sugerencias
    «Olvidar lo aprendido»     borra los plazos aprendidos
    «Abrir al iniciar sesión»  abre Mote al encender el Mac

EOF
}

install_linux() {
  [ "$(uname -m)" = x86_64 ] || { echo "Mote para Linux solo está disponible para x86_64." >&2; exit 1; }
  for tool in curl tar sha256sum; do
    command -v "$tool" >/dev/null || { echo "Falta $tool: instálalo y vuelve a ejecutar este comando." >&2; exit 1; }
  done

  if [ -n "${MOTE_VERSION:-}" ]; then
    tag=linux-v$MOTE_VERSION
  else
    # La API devuelve las releases de la más nueva a la más vieja; la primera linux-v* que no es prerelease es la última.
    releases=$(curl -fsSL "https://api.github.com/repos/$REPO/releases?per_page=100") ||
      { echo "No se pudo consultar GitHub; prueba de nuevo o fija la versión con MOTE_VERSION." >&2; exit 1; }
    tag=$(printf '%s\n' "$releases" | awk '
      /"tag_name":/ { t = $0; sub(/.*"tag_name": *"/, "", t); sub(/".*/, "", t) }
      /"prerelease": *false/ && t ~ /^linux-v/ { print t; exit }')
    [ -n "$tag" ] || { echo "Todavía no hay una versión de Mote para Linux publicada." >&2; exit 1; }
  fi
  version=${tag#linux-v}
  case $version in
    *[!0-9A-Za-z._+-]* | '') echo "Versión no válida: $version" >&2; exit 1 ;;
  esac
  tarball=mote-linux-x86_64-$version.tar.gz
  base=https://github.com/$REPO/releases/download/$tag

  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT INT TERM

  echo "Descargando Mote $version para Linux…"
  curl -fL --progress-bar -o "$TMP/$tarball" "$base/$tarball"
  curl -fsSL -o "$TMP/SHA256SUMS" "$base/SHA256SUMS"
  (cd "$TMP" && grep " $tarball\$" SHA256SUMS | sha256sum -c --quiet -) ||
    { echo "La suma SHA-256 de $tarball no coincide: no se instaló nada." >&2; exit 1; }
  tar -xzf "$TMP/$tarball" -C "$TMP"
  "$TMP/mote-$version/install.sh"

  [ "${MOTE_NO_START:-}" = 1 ] && return
  mote=$HOME/.local/bin/mote
  echo
  if ! "$mote" doctor; then
    echo
    echo "Mote quedó instalado pero no se arrancó: corrige lo que señala «mote doctor» y luego ejecuta"
    echo "  mote login on && systemctl --user start mote"
    return
  fi
  "$mote" login on
  # Una versión anterior abierta, dentro o fuera de systemd, se cierra y se espera a que suelte su candado.
  "$mote" quit >/dev/null 2>&1 || true
  i=0
  while "$mote" status >/dev/null 2>&1; do
    i=$((i + 1))
    [ "$i" -le 50 ] || { echo "La versión anterior de Mote no se cerró; ciérrala con «mote quit» y vuelve a ejecutar este comando." >&2; exit 1; }
    sleep 0.1
  done
  if command -v systemctl >/dev/null && systemctl --user cat mote.service >/dev/null 2>&1; then
    systemctl --user restart mote
  else
    nohup "$mote" >/dev/null 2>&1 &
  fi
  echo "Mote está abierto y se abrirá al iniciar sesión."
}

case "$(uname -s)" in
  Darwin) install_macos ;;
  Linux) install_linux ;;
  *) echo "Mote funciona en macOS y en Linux." >&2; exit 1 ;;
esac
