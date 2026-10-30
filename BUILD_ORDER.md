# Порядок сборки TMC Suite для Linux

Краткая карта сборки. Подробная инструкция — на сайте проекта:
[www.tamic.ru](https://www.tamic.ru/docs/platforms/linux-gui.html#build).

---

## Быстрый путь: одна команда

Все библиотеки и программы собираются разом, порядок зависимостей задаёт CMake:

```sh
build/build_linux.sh
```

Команду выполняют из корня проекта. Число параллельных заданий задаёт переменная `TMC_JOBS` (по умолчанию все
ядра), каталог Qt — переменная `QT`. Сборка проходит **без ошибок и без предупреждений**.

| Что | Папка |
|---|---|
| Программы | `dist/linux-x86-64/bin` |
| Библиотеки | `dist/linux-x86-64/lib` |
| Промежуточные файлы | `build/obj` |
| Журнал сборки | `build/build-linux.log` |

---

## Перед началом (один раз)

1. Ubuntu 24.04 или новее, g++ 13, CMake 3.22 и Ninja:
   `sudo apt install build-essential cmake ninja-build patchelf`.
2. **Qt 6.11** для `gcc_64` с модулем **Qt Shader Tools**: ставится с qt.io в `~/Qt`. Нужна версия не ниже 6.7.
3. **Open CASCADE Technology** (нужен TPL Designer для импорта STEP, зависимость обязательная):
   `sudo apt install libocct-foundation-dev libocct-modeling-algorithms-dev libocct-modeling-data-dev
   libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev`.

---

## Что собирается

### Фаза 1 — библиотеки (6 штук)

| Библиотека | Папка исходников |
|---|---|
| sfile95 | `src/libs/SFILE95` |
| complex | `src/libs/complex` |
| exprint | `src/libs/Expr`, `src/libs/Inter` |
| TMCLibError | `src/libs/TMCLibError` |
| prepr | `src/libs/PREPR` |
| TMCIndan | `src/libs/TMCIndan` |

Общие заголовки — `src/Include`. Слой совместимости с MFC и Windows API — `src/compat`, общие части
интерфейса — `src/gui_common`.

### Фаза 2 — вьюверы

| Программа | Код расчёта и файлов | Интерфейс Qt |
|---|---|---|
| `tmcros` | `src/viewers/Tmcrtout` | `src/viewers/Tmcrtout/qt` |
| `tmcgrout` | `src/viewers/Tmcgrout` | `src/viewers/Tmcgrout/qt` |
| `tmc_dn` | `src/viewers/DiaNapGr`, `src/viewers/DiaNapr` | `src/viewers/DiaNapGr/qt` |

### Фаза 3 — счётные ядра

| Программа | Код расчёта | Интерфейс Qt |
|---|---|---|
| `planarrt_h` | `src/kernels/PlanarRT_H` | `src/kernels/PlanarRT_H/qt`, `src/kernels/qt_common` |
| `planarrt_x` | `src/kernels/PlanarRT_X` | `src/kernels/PlanarRT_X/qt`, `src/kernels/qt_common` |

### Фаза 4 — FieldView и TPL Designer

| Программа | Папка |
|---|---|
| `fieldview` | `src/fieldview` |
| `TplDesigner`, `gen_lr2` | `src/tpl_designer` |

---

## Поставка и установщик

`installer/package_linux.sh` собирает в `dist` три файла: установщик `.deb`, архив `.tar.gz` и образ `.AppImage`.
Образцы заданий, 3D-модели и руководства берутся из папки `TMC_DATA`, они в репозиторий не входят.

---

# Build order of TMC Suite for Linux (English)

A short map of the build. The detailed guide is on the project website:
[www.tamic.ru](https://www.tamic.ru/docs/platforms/linux-gui.html#build).

## Quick way: one command

All libraries and programs are built at once, CMake sets the order of dependencies:

```sh
build/build_linux.sh
```

Run the command from the project root. `TMC_JOBS` sets the number of parallel jobs (all cores by default), `QT`
sets the Qt folder. The build gives **no errors and no warnings**.

| What | Folder |
|---|---|
| Programs | `dist/linux-x86-64/bin` |
| Libraries | `dist/linux-x86-64/lib` |
| Intermediate files | `build/obj` |
| Build log | `build/build-linux.log` |

## Before you start (once)

1. Ubuntu 24.04 or newer, g++ 13, CMake 3.22 and Ninja:
   `sudo apt install build-essential cmake ninja-build patchelf`.
2. **Qt 6.11** for `gcc_64` with the **Qt Shader Tools** module, from qt.io into `~/Qt`. At least 6.7 is required.
3. **Open CASCADE Technology** (TPL Designer needs it for STEP import; the dependency is mandatory):
   `sudo apt install libocct-foundation-dev libocct-modeling-algorithms-dev libocct-modeling-data-dev
   libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev`.

## What is built

The same phases as above: 6 libraries (`src/libs`), the viewers (`src/viewers`), the kernels (`src/kernels`), FieldView
(`src/fieldview`) and TPL Designer (`src/tpl_designer`).

## Package and installer

`installer/package_linux.sh` puts three files into `dist`: the `.deb` installer, the `.tar.gz` archive and the
`.AppImage`. Sample tasks, 3D models and manuals come from the `TMC_DATA` folder; they are not in the repository.
