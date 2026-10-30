#!/bin/bash
# Поставка TMC Suite для Linux: установщик .deb, архив .tar.gz и образ .AppImage из одной раскладки.
#
#   installer/package_linux.sh           сначала build/build_linux.sh
#
# Переменные:
#   QT            каталог Qt (по умолчанию ~/Qt/6.11.1/gcc_64)
#   TMC_DATA      данные поставки (по умолчанию dist/data): samples/, models/,
#                 TMC_Suite_2.0_User_Manual.pdf, TMC_Suite_2.0_Руководство_пользователя.pdf,
#                 TPL-Designer-rukovodstvo.pdf
#   APPIMAGETOOL  appimagetool (по умолчанию ~/appimg/appimagetool.AppImage)
#
# Раскладка одна для всех трёх файлов: bin/ (программы и qt.conf), lib/ (Qt, OpenCASCADE и то,
# что они тянут), plugins/, translations/, share/tmc-suite/ (образцы, руководства, лицензии).
# Программы ищут библиотеки относительно себя ($ORIGIN/../lib), а руководство — в
# <bin>/../share/tmc-suite, поэтому папка работает откуда угодно.
# Описание: https://www.tamic.ru/docs/platforms/linux-gui.html#install
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
VER="$(sed -n 's/^ *VERSION \([0-9.]*\).*/\1/p' CMakeLists.txt | head -1)"
ARCH=$(dpkg --print-architecture)
QT="${QT:-$HOME/Qt/6.11.1/gcc_64}"
BIN="$ROOT/dist/linux-x86-64/bin"
DATA="${TMC_DATA:-$ROOT/dist/data}"
TOOL="${APPIMAGETOOL:-$HOME/appimg/appimagetool.AppImage}"
APPS="planarrt_h planarrt_x tmcros tmcgrout tmc_dn fieldview TplDesigner gen_lr2"
OUT="$ROOT/dist"
command -v patchelf >/dev/null || { echo "нужен patchelf: sudo apt install patchelf"; exit 1; }
for f in $APPS; do [ -x "$BIN/$f" ] || { echo "нет $BIN/$f — сначала build/build_linux.sh"; exit 1; }; done
[ -d "$DATA/samples" ] || { echo "нет $DATA/samples: задайте TMC_DATA"; exit 1; }

# Собираем на диске Linux: на разделе Windows у файлов права 777, а dpkg-deb их не примет.
WORK="$(mktemp -d /tmp/tmc_pkg.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
D="$WORK/tmc-suite-$VER"
SHARE="$D/share/tmc-suite"
mkdir -p "$D"/{bin,lib,plugins,translations} "$SHARE/licenses/bundled"

# --- Программы -------------------------------------------------------------------
for f in $APPS; do install -m 0755 "$BIN/$f" "$D/bin/$f"; strip "$D/bin/$f"; done
cat > "$D/bin/qt.conf" <<'QTCONF'
[Paths]
Prefix=..
Libraries=lib
Plugins=plugins
Translations=translations
QTCONF

# --- Модули Qt -------------------------------------------------------------------
copy_plugin() {   # <подкаталог> [файлы...]
    local sub="$1"; shift
    [ -d "$QT/plugins/$sub" ] || return 0
    mkdir -p "$D/plugins/$sub"
    if [ $# -eq 0 ]; then
        cp -L "$QT/plugins/$sub"/*.so "$D/plugins/$sub/"
    else
        for f in "$@"; do [ -f "$QT/plugins/$sub/$f" ] && cp -L "$QT/plugins/$sub/$f" "$D/plugins/$sub/"; done
    fi
}
copy_plugin platforms libqxcb.so libqwayland.so libqoffscreen.so libqminimal.so
copy_plugin xcbglintegrations
copy_plugin wayland-decoration-client
copy_plugin wayland-graphics-integration-client
copy_plugin wayland-shell-integration
copy_plugin imageformats libqsvg.so libqico.so libqgif.so libqjpeg.so
copy_plugin iconengines
copy_plugin printsupport
copy_plugin platforminputcontexts
cp "$QT/translations/qtbase_ru.qm" "$D/translations/" 2>/dev/null || true

# --- Библиотеки: Qt и OpenCASCADE со всем, чего в обычной системе может не быть ---
# Не кладём то, что есть всегда и зависит от самой системы: glibc, библиотеку C++,
# графику (GL, X11, xcb, Wayland), шину, шрифты. Их берёт система.
SYSTEM='^(ld-linux|linux-vdso|libc|libm|libdl|libpthread|librt|libresolv|libnsl|libutil|libgcc_s|libstdc\+\+|libGL|libEGL|libGLX|libOpenGL|libGLdispatch|libX|libxcb|libxkb|libSM|libICE|libwayland|libdbus|libsystemd|libfontconfig|libfreetype|libexpat|libglib|libgobject|libgthread|libgmodule|libgio|libgssapi|libkrb|libk5|libcom_err|libgcrypt|libgpg|liblzma|libzstd|libz|libbz2|libpng|libbrotli|libharfbuzz|libgraphite|libpcre|libcap|libmount|libblkid|libselinux|libffi|libuuid|libdrm|libgbm|libvulkan|libcups|libavahi|libasound|libpulse)'
list_deps() {
    find "$D/bin" "$D/plugins" "$D/lib" -type f \( -perm -u+x -o -name '*.so*' \) -print0 \
      | LD_LIBRARY_PATH="$QT/lib:$D/lib" xargs -0 -r ldd 2>/dev/null | awk '/=>/ {print $3}' | grep '^/' | sort -u
}
for pass in 1 2 3 4; do
    list_deps | while read -r lib; do
        name="$(basename "$lib")"
        case "$lib" in "$D"/*) continue;; esac
        echo "$name" | grep -qE "$SYSTEM" && continue
        [ -f "$D/lib/$name" ] || cp -L "$lib" "$D/lib/$name"
    done
done

# Пути поиска библиотек — внутри поставки.
for f in "$D"/bin/*; do file -b "$f" | grep -q ELF && patchelf --set-rpath '$ORIGIN/../lib' "$f"; done
find "$D/plugins" -name '*.so' -exec patchelf --set-rpath '$ORIGIN/../../lib' {} \;
find "$D/lib" -name '*.so*' -exec patchelf --set-rpath '$ORIGIN' {} \;
strip --strip-unneeded "$D"/lib/libTK* 2>/dev/null || true

# Проверка: ни одна библиотека Qt не берётся из системы или каталога сборки, ничего не потеряно.
bad=$(find "$D/bin" "$D/plugins" -type f \( -perm -u+x -o -name '*.so' \) ! -name 'qt.conf' -print0 \
      | LD_LIBRARY_PATH= xargs -0 -r ldd 2>/dev/null | grep -E 'not found|libQt6|libTK' | grep -v "$D" | sort -u || true)
if [ -n "$bad" ]; then echo "ОШИБКА: зависимости вне поставки:"; echo "$bad"; exit 1; fi

# --- Данные, руководства, лицензии ------------------------------------------------
cp -r "$DATA/samples" "$SHARE/samples"
[ -d "$DATA/models" ] && cp -r "$DATA/models" "$SHARE/models"
cp "$DATA"/*.pdf "$SHARE/"
cp LICENSE NOTICE README.md CHANGELOG.md "$SHARE/"
cp -r src/resources/licenses/. "$SHARE/licenses/"
# Условия лицензий библиотек, вложенных в поставку (кроме Qt и OpenCASCADE: они есть в licenses/).
for l in "$D"/lib/*.so*; do
    n="$(basename "$l")"
    case "$n" in libQt6*|libTK*|libicu*) continue;; esac
    p="$(dpkg -S "/usr/lib/x86_64-linux-gnu/$n" 2>/dev/null | head -1 | cut -d: -f1 || true)"
    [ -n "$p" ] && [ -f "/usr/share/doc/$p/copyright" ] && cp "/usr/share/doc/$p/copyright" "$SHARE/licenses/bundled/$p.txt"
done
chmod -R u+rwX,go+rX,go-w "$D"
du -sh "$D"

mkdir -p "$OUT"
# --- 1. Установщик .deb -----------------------------------------------------------
PKG="$WORK/tmc-suite_${VER}_${ARCH}"
mkdir -p "$PKG/opt" "$PKG/DEBIAN" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/mime/packages" \
         "$PKG/usr/share/icons/hicolor/scalable/apps" "$PKG/usr/share/icons/hicolor/256x256/apps" "$PKG/usr/share/doc/tmc-suite"
cp -a "$D" "$PKG/opt/tmc-suite"
for f in planarrt_h planarrt_x tmcros tmcgrout tmc_dn fieldview TplDesigner; do ln -s "/opt/tmc-suite/bin/$f" "$PKG/usr/bin/$f"; done
cp LICENSE "$PKG/usr/share/doc/tmc-suite/copyright"
ICONS="$ROOT/src/resources/icons/app"
desktop() {   # <каталог> <exec-префикс> <exe> <значок> <en> <ru> <типы> <en> <ru>
    local dir="$1" pre="$2" exe="$3" icon="$4" en="$5" ru="$6" mime="$7" cmt_en="$8" cmt_ru="$9"
    cat > "$dir/tmc-suite-$icon.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Version=1.0
Name=$en
Name[ru]=$ru
Comment=$cmt_en
Comment[ru]=$cmt_ru
Exec=$pre$exe %f
Icon=tmc-suite-$icon
Terminal=false
Categories=Science;Physics;Engineering;Education;
MimeType=$mime
StartupNotify=true
StartupWMClass=$exe
DESKTOP
}
entries() {   # <каталог> <exec-префикс>
    desktop "$1" "$2" planarrt_h  planarrt_h  "PlanarRT H — solver (H-polarization)" "PlanarRT H — расчёт (H-поляризация)" "application/x-tmc-task;" \
        "TMC Suite computational kernel, H-polarization" "Счётное ядро TMC Suite, H-поляризация"
    desktop "$1" "$2" planarrt_x  planarrt_x  "PlanarRT X — solver (X-mode, plasma)" "PlanarRT X — расчёт (X-мода, плазма)" "application/x-tmc-task;" \
        "TMC Suite computational kernel, X-mode and plasma" "Счётное ядро TMC Suite, X-мода и плазма"
    desktop "$1" "$2" tmcgrout    tmcgrout    "TMCGROUT — S-matrix viewer" "TMCGROUT — просмотр S-матриц" "application/x-tmc-smatrix;application/x-tmc-touchstone;" \
        "Frequency characteristics of the S-matrix" "Частотные характеристики S-матрицы"
    desktop "$1" "$2" tmcros      tmcros      "TMCROS — output signal viewer" "TMCROS — выходной сигнал" "application/x-tmc-signal;" \
        "Output signals in time" "Выходные сигналы во времени"
    desktop "$1" "$2" tmc_dn      tmc_dn      "TMC_DN — radiation patterns" "TMC_DN — диаграммы направленности" "application/x-tmc-pattern;application/x-tmc-dn-data;" \
        "Radiation patterns" "Диаграммы направленности"
    desktop "$1" "$2" fieldview   fieldview   "FieldView — field viewer" "FieldView — просмотр полей" "application/x-tmc-field;" \
        "Electromagnetic field and topology" "Электромагнитное поле и топология"
    desktop "$1" "$2" TplDesigner tpldesigner "TPL Designer — task editor" "TPL Designer — редактор заданий" "application/x-tmc-task;" \
        "Task files (.tpl) for TMC Suite kernels" "Файлы заданий (.tpl) для ядер TMC Suite"
}
entries "$PKG/usr/share/applications" /opt/tmc-suite/bin/
for icon in planarrt_h planarrt_x tmcgrout tmcros tmc_dn fieldview tpldesigner; do
    install -m 0644 "$ICONS/$icon.svg"       "$PKG/usr/share/icons/hicolor/scalable/apps/tmc-suite-$icon.svg"
    install -m 0644 "$ICONS/${icon}_256.png" "$PKG/usr/share/icons/hicolor/256x256/apps/tmc-suite-$icon.png"
done
install -m 0644 installer/tmc-suite-mime.xml "$PKG/usr/share/mime/packages/tmc-suite.xml"

# Зависимости снимаются с самих файлов: то, что лежит в пакете, не считается.
DEPS=$(find "$PKG/opt/tmc-suite/bin" "$PKG/opt/tmc-suite/lib" "$PKG/opt/tmc-suite/plugins" -type f \( -perm -u+x -o -name '*.so*' \) ! -name 'qt.conf' -print0 \
        | xargs -0 -r ldd 2>/dev/null | awk '/=>/ {print $3}' | grep '^/' | sort -u \
        | while read -r lib; do r="$(readlink -f "$lib")"; case "$r" in "$WORK"/*) ;; *) echo "$r";; esac; done \
        | sort -u | xargs -r dpkg -S 2>/dev/null | cut -d: -f1 | tr ',' '\n' | sed 's/^ *//; s/ *$//' \
        | sort -u | tr '\n' ',' | sed 's/,$//; s/,/, /g')
SIZE=$(du -sk "$PKG" | cut -f1)
cat > "$PKG/DEBIAN/control" <<CONTROL
Package: tmc-suite
Version: $VER
Section: science
Priority: optional
Architecture: $ARCH
Installed-Size: $SIZE
Depends: $DEPS
Recommends: ocl-icd-libopencl1
Suggests: clinfo
Maintainer: K. N. Klimov
Homepage: https://www.tamic.ru
Description: TMC Suite - electrodynamic simulation of planar structures
 Computational kernels PlanarRT H and PlanarRT X (processor or video card via
 OpenCL), viewers TMCROS, TMCGROUT, TMC_DN, FieldView and the task editor
 TPL Designer. Qt 6 and OpenCASCADE are inside the package.
CONTROL
for s in postinst postrm; do
    cat > "$PKG/DEBIAN/$s" <<'SCRIPT'
#!/bin/sh
set -e
command -v update-mime-database >/dev/null && update-mime-database /usr/share/mime || true
command -v update-desktop-database >/dev/null && update-desktop-database -q /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true
exit 0
SCRIPT
    chmod 0755 "$PKG/DEBIAN/$s"
done
chmod -R u+rwX,go+rX,go-w "$PKG"
dpkg-deb --build --root-owner-group -Zxz "$PKG" "$OUT/tmc-suite_${VER}_${ARCH}.deb" >/dev/null

# --- 2. Архив .tar.gz -------------------------------------------------------------
tar -C "$WORK" --owner=0 --group=0 -czf "$OUT/tmc-suite-$VER-linux-x86-64.tar.gz" "tmc-suite-$VER"

# --- 3. Образ .AppImage -----------------------------------------------------------
if [ -x "$TOOL" ]; then
    A="$WORK/AppDir"
    mkdir -p "$A/usr/share/applications" "$A/usr/share/icons/hicolor/256x256/apps"
    cp -a "$D"/. "$A/usr/"
    entries "$A/usr/share/applications" ""
    for icon in planarrt_h planarrt_x tmcgrout tmcros tmc_dn fieldview tpldesigner; do
        install -m 0644 "$ICONS/${icon}_256.png" "$A/usr/share/icons/hicolor/256x256/apps/tmc-suite-$icon.png"
    done
    sed "s/@VERSION@/$VER/g" installer/apprun.sh > "$A/AppRun"
    chmod 0755 "$A/AppRun"
    cp "$A/usr/share/applications/tmc-suite-planarrt_h.desktop" "$A/tmc-suite.desktop"
    sed -i 's/^Exec=.*/Exec=AppRun %f/; s/^Name=.*/Name=TMC Suite/; /^Name\[ru\]/d; s/^Icon=.*/Icon=tmc-suite/; /^StartupWMClass/d; s/^MimeType=.*/MimeType=application\/x-tmc-task;/' "$A/tmc-suite.desktop"
    cp "$ICONS/planarrt_h_256.png" "$A/tmc-suite.png"
    ARCH=x86_64 "$TOOL" --appimage-extract-and-run --no-appstream "$A" "$OUT/TMC_Suite-$VER-x86_64.AppImage" >"$WORK/appimage.log" 2>&1 \
        || { tail -20 "$WORK/appimage.log"; exit 1; }
    chmod 0755 "$OUT/TMC_Suite-$VER-x86_64.AppImage"
else
    echo "нет $TOOL — образ .AppImage не собран"
fi

cd "$OUT"
for f in "tmc-suite_${VER}_${ARCH}.deb" "tmc-suite-$VER-linux-x86-64.tar.gz" "TMC_Suite-$VER-x86_64.AppImage"; do
    [ -f "$f" ] && { sha256sum "$f" > "$f.sha256"; du -h "$f"; }
done
