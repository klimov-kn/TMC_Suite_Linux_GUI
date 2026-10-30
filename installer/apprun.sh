#!/bin/bash
# Один образ — семь программ. Какую запускать, определяется так:
#   1) по имени, под которым вызвали образ (переименуйте или сделайте ссылку);
#   2) первым доводом:  ./TMC_Suite.AppImage fieldview поле.ex
#   3) иначе запускается PlanarRT_H.
HERE="$(dirname "$(readlink -f "${0}")")"
export APPDIR="${APPDIR:-$HERE}"
export PATH="$HERE/usr/bin:$PATH"
export XDG_DATA_DIRS="$HERE/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

APPS="tmcros tmcgrout tmc_dn fieldview planarrt_h planarrt_x TplDesigner"
is_app() { case " $APPS " in *" $1 "*) return 0 ;; esac; return 1; }

usage() {
    cat <<USAGE
TMC Suite @VERSION@ — electrodynamic simulation of planar structures
image for Linux (x86-64), seven programs in one file

Usage:
  ./TMC_Suite-@VERSION@-x86_64.AppImage <program> [file]
  ./TMC_Suite-@VERSION@-x86_64.AppImage                  PlanarRT_H

Programs:
  planarrt_h    kernel, H-polarization
  planarrt_x    kernel, X-mode, magnetized plasma
  tmcgrout      scattering-matrix characteristics
  tmc_dn        radiation patterns
  tmcros        time-domain signals
  fieldview     electromagnetic fields
  TplDesigner   task editor

A link with the program name needs no argument:
  ln -s TMC_Suite-@VERSION@-x86_64.AppImage fieldview && ./fieldview field.ex

Calculation without windows:
  ./TMC_Suite-@VERSION@-x86_64.AppImage planarrt_h /full/path/task.tpl -Arb

Manual: --manual prints the path of the PDF inside the image.
Project site: https://www.tamic.ru
USAGE
}

self="$(basename "${ARGV0:-$0}")"
self="${self%.AppImage}"

prog=""
if is_app "$self"; then
    prog="$self"
elif [ -n "${1:-}" ] && is_app "$1"; then
    prog="$1"; shift
fi

if [ -z "$prog" ]; then
    case "${1:-}" in
        --help|-h|--list) usage; exit 0 ;;
        --manual) ls "$HERE"/usr/share/tmc-suite/TMC_Suite_*.pdf; exit 0 ;;
    esac
    prog="planarrt_h"
fi

exec "$HERE/usr/bin/$prog" "$@"
