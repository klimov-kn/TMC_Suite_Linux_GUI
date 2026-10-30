#!/bin/bash
# Сборка всего пакета: библиотеки, ядра, вьюверы, FieldView, TPL Designer.
#
#   build/build_linux.sh [цель...]        по умолчанию — всё
#
# Нужны g++ 13, CMake, Ninja, Qt 6.11 (переменная QT, по умолчанию ~/Qt/6.11.1/gcc_64)
# и OpenCASCADE (пакеты libocct-*-dev). Подробно:
# https://www.tamic.ru/docs/platforms/linux-gui.html#build
#
# Программы — dist/linux-x86-64/bin, библиотеки — dist/linux-x86-64/lib, промежуточные
# файлы — build/obj, журнал — build/build-linux.log. Сборка не останавливается на первой
# ошибке: все ошибки видны за один проход.
set -o pipefail
cd "$(dirname "$0")/.."

QT="${QT:-$HOME/Qt/6.11.1/gcc_64}"
OBJ=build/obj
LOG=build/build-linux.log

if [ ! -f "$QT/lib/cmake/Qt6/Qt6Config.cmake" ]; then
    echo "Qt не найден в $QT. Установите Qt 6.11 (gcc_64) или задайте QT=<путь>."
    exit 1
fi

if [ ! -f "$OBJ/build.ninja" ]; then
    cmake -S . -B "$OBJ" -G Ninja -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_PREFIX_PATH="$QT" ${OCCT_DIR:+-DOpenCASCADE_DIR="$OCCT_DIR"} > build/configure.log 2>&1 \
        || { tail -40 build/configure.log; exit 1; }
fi

TARGETS=""
for t in "$@"; do TARGETS="$TARGETS --target $t"; done

cmake --build "$OBJ" -j "${TMC_JOBS:-$(nproc)}" $TARGETS -- -k 0 > "$LOG" 2>&1
rc=$?
echo "код $rc, журнал $LOG"
exit $rc
