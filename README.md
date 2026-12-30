<div align="center">

<img src=".github/images/banner_en.png" alt="TMC Suite — electrodynamic simulation of planar structures" width="100%">

# TMC Suite for Linux

**Scientific software package for electrodynamic simulation of planar structures**

C++ · Qt 6 · Linux (x86-64)

**English** · [Русский](#tmc-suite-для-linux-русская-версия)

</div>

---

## Overview

**TMC Suite** is an authorial scientific software package by **K. N. Klimov** for electrodynamic
computation and visualization of planar structures (H-polarization and X-mode). It computes
scattering matrices, radiation (directional) patterns, time-domain signals and electromagnetic
fields, and provides interactive viewers to explore the results.

This repository is the **Linux edition with the graphical interface**: **7 programs** and
**6 libraries**. Version 2.2 corresponds to the Windows edition 5.2: the same windows, menus and
toolbars, the same computational code. File formats are compatible: a task calculated on Windows
opens here, and a result calculated here opens on Windows.

## Components

### Computational kernels
| Program | Executable | Purpose |
|---|---|---|
| **PlanarRT_H** | `planarrt_h` | Time-domain Rt-network solver, H-polarization |
| **PlanarRT_X** | `planarrt_x` | Time-domain Rt-network solver, X-mode (incl. magnetized plasma) |

### Viewers & tools
| Program | Executable | Purpose |
|---|---|---|
| **TMCGROUT** | `tmcgrout` | Scattering-matrix plots |
| **TMC_DN** | `tmc_dn` | Radiation (directional) patterns |
| **TMCROS** | `tmcros` | Time-domain signals |
| **FieldView** | `fieldview` | Interactive visualization of electromagnetic fields (Qt RHI) |
| **TPL Designer** | `TplDesigner` | Visual editor of `.tpl` tasks, import of STEP, STL and OBJ models |

### Libraries
`SFILE95` · `complex` · `exprint` · `TMCLibError` · `PREPR` · `TMCIndan`

## Screenshots

| Field visualization (FieldView) | Task editor (TPL Designer) |
|---|---|
| ![FieldView](.github/images/fieldview_en.png) | ![TPL Designer](.github/images/tpl_designer_en.png) |

| Scattering matrix (TMCGROUT) | Radiation pattern (TMC_DN) |
|---|---|
| ![TMCGROUT](.github/images/tmcgrout_en.png) | ![TMC_DN](.github/images/tmc_dn_en.png) |

| Signals (TMCROS) | Solver at work (PlanarRT_H) |
|---|---|
| ![TMCROS](.github/images/tmcros_en.png) | ![PlanarRT_H](.github/images/planarrt_h_en.png) |

## Installation

All three deliveries are in [Releases](../../releases). 64-bit Linux with glibc 2.39 or newer (Ubuntu
24.04); about 300 MB of disk space. Each one contains all seven programs, sample tasks and the user
manual in Russian and English. Qt 6 and OpenCASCADE are inside.

| File | Purpose |
|---|---|
| `tmc-suite_2.2.0_amd64.deb` | Installer for Ubuntu, Debian and other systems with `apt` |
| `tmc-suite-2.2.0-linux-x86-64.tar.gz` | Archive: unpack and run, no installation |
| `TMC_Suite-2.2.0-x86_64.AppImage` | One file for any distribution |

**Installer:**

```sh
sudo apt install ./tmc-suite_2.2.0_amd64.deb
```

The programs go to `/opt/tmc-suite`, with menu entries, icons, file types and commands
(`planarrt_h`, `fieldview` and so on). Remove with `sudo apt remove tmc-suite`.

**Archive:**

```sh
tar -xzf tmc-suite-2.2.0-linux-x86-64.tar.gz
tmc-suite-2.2.0/bin/planarrt_h
```

**AppImage:**

```sh
chmod +x TMC_Suite-2.2.0-x86_64.AppImage
./TMC_Suite-2.2.0-x86_64.AppImage fieldview field.ex
```

Without an argument it opens PlanarRT_H; `--help` lists the programs. Step by step:
[installation guide](https://www.tamic.ru/docs/install/linux.html).

## Running a calculation from the terminal

The kernels calculate a task without user actions and report to the terminal. Give the full path to
the task: its folder is where the included files are looked for and the results are written.

```sh
planarrt_h ~/calc/horn.tpl -Arb -Time
echo $?
```

![Terminal output](.github/images/console_en.png)

On a machine without a display, add `QT_QPA_PLATFORM=offscreen` before the command.

| Key | What it does |
|---|---|
| `-Arb` | calculate all steps and always close the window at the end |
| `-Ar` | calculate all steps; after an error the window stays open |
| `-Time` | write the calculation time report next to the task |
| `-GPU`, `-GPU:n` | calculate on the video card, or on card number `n` (from 0) |
| `-CPU` | calculate on the processor, even if the video card is switched on in the settings |

| Exit code | Meaning |
|---|---|
| 0 | all steps are calculated |
| 1 | error in the task |
| 2 | error during the calculation (the sweep is calculated to the end) |
| 3 | the calculation was stopped |

`planarrt_x` works in the same way.

## Video card

The main part of the calculation can run on a video card, up to tens of times faster on large grids.
The numbers do not change: the card gives the same results as the processor, bit for bit.

| Item | Details |
|---|---|
| Video card | any card with **OpenCL 1.2** and **double precision** (`cl_khr_fp64`), NVIDIA or AMD, with a current driver |
| Install | `sudo apt install ocl-icd-libopencl1` and the card driver: the proprietary driver for NVIDIA, the driver with OpenCL (ROCm) for AMD. CUDA is not needed |
| Check | `clinfo` shows the card |
| Memory on the card | about 32 bytes per node for H and 96 bytes per node for X; 16 GB hold about 449 and 149 million nodes |
| How to switch on | **Config → Compute (GPU)**: the window checks the card and estimates the speed-up for your machine |
| From the terminal | keys `-GPU`, `-GPU:n`, `-CPU` |
| Stays on the processor | small grids (below 150 thousand nodes for H, 60 thousand for X; `TMC_GPU_MIN_NODES` changes it), and grids that do not fit into the card's memory; the time report gives the reason |

Tasks with field output are sped up less: the whole grid is copied from the card.

The match with the processor on Linux was checked on 45 tasks through pocl, an OpenCL implementation
on the processor. No version has been run on a real video card under Linux yet.
More: [video card on Linux](https://www.tamic.ru/docs/platforms/linux-gui.html#gpu),
[manual chapter](https://www.tamic.ru/docs/user-manual/gpu.html).

## Input format

The kernels read `.tpl` task files. The language is described on the website:
[`.tpl` language guide](https://www.tamic.ru/docs/user-manual/tpl-guide.html). TPL Designer writes the same
files without manual typing.

## What's new in 2.2

- **Port for a set of frequencies** (multiplexer, scheme by K. N. Klimov). A set of tones from a `.sig` file is computed in one run, and the port
  is matched at every tone. It turns on by itself; pulses and single-frequency tasks are computed as before.
- **Ideal absorber** `ABSORBER_IDEAL`: no reflection at any angle of incidence (below 0.1 % up to 80° with 8 grid steps).
- **Field sensors**: the `SENSOR` line writes the field at a point, on a line or on an arc.
- **Errors in a task** are reported all at once, with the file, the line and advice.
- **Light theme** in all programs, files can be dropped on any window.
- **Viewers**: Smith chart and matching, Z/Y/ABCD, reflectometry, spectra and resonances, polar patterns, RCS; probes, line profile, difference of
  two runs and maximum maps in FieldView.
- **TPL Designer**: “Run in kernel”, sensors in the drawing, “Absorber at the edges”, H ↔ X conversion of a waveguide.

The same code as in the Windows edition 5.2. Full list: [`CHANGELOG.md`](CHANGELOG.md).

## What's new in 2.1

- **Kits from videos** in the TPL Designer sample library: 15 sets of ready tasks (waveguide components, horns, filters,
  an anechoic chamber, ground-penetrating radar, RCS, a tokamak, a rocket plume, a hypersonic vehicle in plasma). Each
  kit has a datasheet with results, pictures and the `run_all.sh` script that computes the whole set.
- **TPL Designer:** own signal envelope `Amp(t, f)`, an “ε by frequency” table, the wave type of a passive port.
- **Multi-frequency S-matrix** is corrected for ports in a dielectric and in plasma as well, not only in a vacuum.
- **Touching and overlapping `MAGNETIC` walls** are computed as one wall. **Recompute the tasks with several
  touching walls**: their phase was wrong.
- **Windows paths in tasks** work: `#include inc\def.h`, signal files, ε tables and result names with a backslash, folder
  names in any letter case.
- **Closing a kernel window** after a calculation could rarely crash the program; fixed.

![Kits from videos in TPL Designer](.github/images/tpl_designer_kits_en.png)

The same code as in the Windows edition 5.1. Full list: [`CHANGELOG.md`](CHANGELOG.md).

## What's new in 2.0

- **Interface of the Windows edition 5.0**: dark theme, the same toolbars and program icons, Russian
  and English languages.
- **All fixes of the kernels and programs** of the Windows edition, multi-frequency calculation,
  radiation patterns over the border, grids above 2³¹ nodes.
- **Calculation on a video card** through OpenCL.
- **TPL Designer** is now part of the package; **FieldView** draws through Qt RHI.
- **Three deliveries**: `.deb` installer, `.tar.gz` archive and `.AppImage`, with the user manual in
  two languages in each.
- **Code refactoring**: 426 code files instead of 550, Windows, macOS and DOS branches and dead code
  removed, everything documented with links to the website, a build without errors and warnings.

## Building

```sh
sudo apt install build-essential cmake ninja-build patchelf libocct-foundation-dev \
    libocct-modeling-algorithms-dev libocct-modeling-data-dev libocct-data-exchange-dev \
    libocct-ocaf-dev libocct-visualization-dev libgl1-mesa-dev libxkbcommon-dev
build/build_linux.sh
```

Qt 6.11 goes to `~/Qt` from [qt.io](https://www.qt.io/download-open-source), with the Qt Shader Tools module;
another path is set by the `QT` variable. Programs appear in `dist/linux-x86-64/bin`. Build order:
[`BUILD_ORDER.md`](BUILD_ORDER.md); step by step:
[build guide](https://www.tamic.ru/docs/platforms/linux-gui.html#build).

## Other systems

| Repository | What it is |
|---|---|
| **this repository** | Linux, all programs on Qt 6 |
| [TMC Suite for Linux (console)](https://github.com/klimov-kn/TMC_Suite_Linux_Console) | Linux, computation kernels without windows |
| [TMC Suite](https://github.com/klimov-kn/TMC_Suite) | Windows, Qt 6, 64 bits |
| [TMC Suite for macOS](https://github.com/klimov-kn/TMC_Suite_MacOS) | macOS, universal build for Apple Silicon and Intel |

## Documentation

Documentation in Russian and English — user manuals, the `.tpl` language reference, the code
reference and the build guide — is published on the project website
[www.tamic.ru](https://www.tamic.ru). Comments in the source code link to the corresponding pages.
This edition: [Linux with the graphical interface](https://www.tamic.ru/docs/platforms/linux-gui.html).

Defects and questions: [Issues](../../issues).

## Author & links

- **Author:** K. N. Klimov
- **Website:** [www.tamic.ru](https://www.tamic.ru)

## License

[Apache License 2.0](LICENSE). See also [`NOTICE`](NOTICE).

---

<div align="center">

<img src=".github/images/banner_ru.png" alt="TMC Suite — электродинамический расчёт планарных структур" width="100%">

# TMC Suite для Linux (русская версия)

**Научный пакет для электродинамического расчёта планарных структур**

C++ · Qt 6 · Linux (x86-64)

[English](#tmc-suite-for-linux) · **Русский**

</div>

---

## О проекте

**TMC Suite** — авторский научный пакет **К. Н. Климова** для электродинамического расчёта и
визуализации планарных структур (H-поляризация и X-мода). Пакет считает матрицы рассеяния, диаграммы
направленности, сигналы во времени и электромагнитные поля, а вьюверы показывают результаты.

Этот репозиторий — **версия для Linux с графическим интерфейсом**: **7 программ** и **6 библиотек**.
Версия 2.2 соответствует Windows-версии 5.2: те же окна, меню и панели, тот же расчётный код. Форматы
файлов совместимы: задание, посчитанное на Windows, открывается здесь, а результат, посчитанный здесь,
открывается на Windows.

## Состав

### Счётные ядра
| Программа | Команда | Назначение |
|---|---|---|
| **PlanarRT_H** | `planarrt_h` | Расчёт Rt-сетями во временной области, H-поляризация |
| **PlanarRT_X** | `planarrt_x` | Расчёт Rt-сетями во временной области, X-мода (в том числе подмагниченная плазма) |

### Вьюверы и средства
| Программа | Команда | Назначение |
|---|---|---|
| **TMCGROUT** | `tmcgrout` | Графики матрицы рассеяния |
| **TMC_DN** | `tmc_dn` | Диаграммы направленности |
| **TMCROS** | `tmcros` | Сигналы во времени |
| **FieldView** | `fieldview` | Просмотр электромагнитных полей (Qt RHI) |
| **TPL Designer** | `TplDesigner` | Визуальный редактор заданий `.tpl`, импорт моделей STEP, STL и OBJ |

### Библиотеки
`SFILE95` · `complex` · `exprint` · `TMCLibError` · `PREPR` · `TMCIndan`

## Скриншоты

| Просмотр поля (FieldView) | Редактор заданий (TPL Designer) |
|---|---|
| ![FieldView](.github/images/fieldview_ru.png) | ![TPL Designer](.github/images/tpl_designer_ru.png) |

| Матрица рассеяния (TMCGROUT) | Диаграмма направленности (TMC_DN) |
|---|---|
| ![TMCGROUT](.github/images/tmcgrout_ru.png) | ![TMC_DN](.github/images/tmc_dn_ru.png) |

| Сигналы (TMCROS) | Ядро во время счёта (PlanarRT_H) |
|---|---|
| ![TMCROS](.github/images/tmcros_ru.png) | ![PlanarRT_H](.github/images/planarrt_h_ru.png) |

## Установка

Все три поставки — на странице [Releases](../../releases). 64-разрядный Linux с glibc 2.39 или новее
(Ubuntu 24.04), около 300 МБ на диске. В каждой — все семь программ, образцы заданий и руководство
пользователя на русском и английском. Qt 6 и OpenCASCADE лежат внутри.

| Файл | Для чего |
|---|---|
| `tmc-suite_2.2.0_amd64.deb` | Установщик для Ubuntu, Debian и других систем с `apt` |
| `tmc-suite-2.2.0-linux-x86-64.tar.gz` | Архив: распаковать и запускать, без установки |
| `TMC_Suite-2.2.0-x86_64.AppImage` | Один файл для любого дистрибутива |

**Установщик:**

```sh
sudo apt install ./tmc-suite_2.2.0_amd64.deb
```

Программы ставятся в `/opt/tmc-suite`, появляются пункты меню, значки, типы файлов и команды
(`planarrt_h`, `fieldview` и другие). Удаление: `sudo apt remove tmc-suite`.

**Архив:**

```sh
tar -xzf tmc-suite-2.2.0-linux-x86-64.tar.gz
tmc-suite-2.2.0/bin/planarrt_h
```

**AppImage:**

```sh
chmod +x TMC_Suite-2.2.0-x86_64.AppImage
./TMC_Suite-2.2.0-x86_64.AppImage fieldview поле.ex
```

Без довода открывается PlanarRT_H, ключ `--help` показывает список программ. Подробно:
[инструкция по установке](https://www.tamic.ru/docs/install/linux.html).

## Запуск расчёта из терминала

Ядра считают задание без участия человека и сообщают о ходе в терминал. Указывайте полный путь к
заданию: в его папке ищутся включаемые файлы и туда пишутся результаты.

```sh
planarrt_h ~/calc/horn.tpl -Arb -Time
echo $?
```

![Вывод в терминал](.github/images/console_ru.png)

На машине без экрана добавьте перед командой `QT_QPA_PLATFORM=offscreen`.

| Ключ | Что делает |
|---|---|
| `-Arb` | посчитать все шаги и всегда закрыть окно в конце |
| `-Ar` | посчитать все шаги; после ошибки окно остаётся открытым |
| `-Time` | записать рядом с заданием отчёт о времени расчёта |
| `-GPU`, `-GPU:n` | считать на видеокарте или на карте с номером `n` (с 0) |
| `-CPU` | считать на процессоре, даже если видеокарта включена в настройках |

| Код завершения | Значение |
|---|---|
| 0 | все шаги посчитаны |
| 1 | ошибка задания |
| 2 | ошибка при расчёте (свип считается до конца) |
| 3 | расчёт остановлен |

`planarrt_x` работает так же.

## Видеокарта

Основная часть расчёта может идти на видеокарте, на больших сетках в десятки раз быстрее. Числа не
меняются: карта даёт те же результаты, что процессор, бит в бит.

| Что | Подробности |
|---|---|
| Видеокарта | любая с **OpenCL 1.2** и **двойной точностью** (`cl_khr_fp64`), NVIDIA или AMD, со свежим драйвером |
| Что поставить | `sudo apt install ocl-icd-libopencl1` и драйвер карты: для NVIDIA проприетарный, для AMD с OpenCL (ROCm). CUDA не нужна |
| Проверка | `clinfo` показывает карту |
| Память на карте | около 32 байт на узел у H и 96 байт у X; в 16 ГБ помещается около 449 и 149 млн узлов |
| Как включить | **Настройки → Вычисления (GPU)**: окно проверяет карту и оценивает ускорение на вашей машине |
| Из терминала | ключи `-GPU`, `-GPU:n`, `-CPU` |
| Остаётся на процессоре | малые сетки (меньше 150 тысяч узлов у H и 60 тысяч у X; порог меняет `TMC_GPU_MIN_NODES`) и сетки, которые не помещаются в память карты; причину пишет отчёт о времени |

Задания с выводом поля ускоряются меньше: всю сетку приходится копировать с карты.

Совпадение с процессором на Linux проверено на 45 заданиях через pocl — реализацию OpenCL на
процессоре. На настоящей видеокарте под Linux пакет пока не запускался.
Подробнее: [видеокарта на Linux](https://www.tamic.ru/docs/platforms/linux-gui.html#gpu),
[глава руководства](https://www.tamic.ru/docs/user-manual/gpu.html).

## Формат входных данных

Ядра читают файлы заданий `.tpl`. Язык описан на сайте:
[руководство по языку `.tpl`](https://www.tamic.ru/docs/user-manual/tpl-guide.html). TPL Designer пишет те же
файлы без ручного набора.

## Что нового в версии 2.2

- **Порт для набора частот** (мультиплексор, схема К. Н. Климова). Набор тонов из файла `.sig` считается за один прогон, и порт согласован
  на каждом тоне. Включается сам; импульсы и одночастотные задания считаются как раньше.
- **Идеальный поглотитель** `ABSORBER_IDEAL`: не отражает под любым углом (меньше 0,1 % до 80° при 8 шагах сетки).
- **Датчики поля**: строка `SENSOR` записывает поле в точке, на линии или на дуге.
- **Ошибки в задании** сообщаются все сразу, с файлом, строкой и советом.
- **Светлое оформление** во всех программах, файл можно бросить в любое окно.
- **Вьюверы**: диаграмма Смита и согласование, Z/Y/ABCD, рефлектограмма, спектры и резонансы, полярные диаграммы, ЭПР; в FieldView — значения в
  точке, профиль, разность двух расчётов, карта максимумов.
- **TPL Designer**: «Рассчитать в ядре», датчики на чертеже, «Поглотитель по краям», перевод волновода между H и X.

Код тот же, что в версии для Windows 5.2. Полный список — в [`CHANGELOG.md`](CHANGELOG.md).

## Что нового в версии 2.1

- **«Комплекты из роликов»** в библиотеке TPL Designer: 15 наборов готовых заданий (волноводные узлы, рупоры, фильтры,
  безэховая камера, георадар, ЭПР, токамак, факел ракетного двигателя, гиперзвуковой аппарат в плазме). У каждого —
  паспорт с результатами, картинки и сценарий `run_all.sh`, который считает весь набор.
- **TPL Designer:** своя огибающая сигнала `Amp(t, f)`, таблица «ε по частотам», тип волны у пассивного входа.
- **Многочастотная S-матрица** исправляется и для портов в диэлектрике и плазме, а не только в вакууме.
- **Соприкасающиеся и перекрывающиеся стенки `MAGNETIC`** считаются как одна стенка. **Задания с несколькими
  соприкасающимися стенками нужно пересчитать**: фаза в них была неверна.
- **Пути Windows в заданиях** работают: `#include inc\def.h`, файлы сигнала, таблицы ε и имена результатов с обратной
  косой чертой, имена папок в любом регистре.
- **Закрытие окна ядра** после расчёта изредка роняло программу; исправлено.

![Комплекты из роликов в TPL Designer](.github/images/tpl_designer_kits_ru.png)

Код тот же, что в Windows-версии 5.1. Полный список — в [`CHANGELOG.md`](CHANGELOG.md).

## Что нового в версии 2.0

- **Интерфейс Windows-версии 5.0**: тёмная тема, те же панели и значки программ, русский и английский
  языки.
- **Все исправления ядер и программ** Windows-версии, многочастотный расчёт, диаграммы направленности по
  границе, сетки больше 2³¹ узлов.
- **Расчёт на видеокарте** через OpenCL.
- **TPL Designer** вошёл в пакет; **FieldView** выводит изображение через Qt RHI.
- **Три поставки**: установщик `.deb`, архив `.tar.gz` и `.AppImage`, в каждой руководство на двух языках.
- **Рефакторинг кода**: 426 файлов кода вместо 550, убраны ветки Windows, macOS, DOS и мёртвый код, всё
  описано со ссылками на сайт, сборка без ошибок и предупреждений.

## Сборка

```sh
sudo apt install build-essential cmake ninja-build patchelf libocct-foundation-dev \
    libocct-modeling-algorithms-dev libocct-modeling-data-dev libocct-data-exchange-dev \
    libocct-ocaf-dev libocct-visualization-dev libgl1-mesa-dev libxkbcommon-dev
build/build_linux.sh
```

Qt 6.11 ставится в `~/Qt` с [qt.io](https://www.qt.io/download-open-source), с модулем Qt Shader Tools; другой
путь задаёт переменная `QT`. Программы появляются в `dist/linux-x86-64/bin`. Порядок сборки:
[`BUILD_ORDER.md`](BUILD_ORDER.md), подробно:
[инструкция по сборке](https://www.tamic.ru/docs/platforms/linux-gui.html#build).

## Другие системы

| Репозиторий | Что это |
|---|---|
| **этот репозиторий** | Linux, все программы на Qt 6 |
| [TMC Suite для Linux (консольная)](https://github.com/klimov-kn/TMC_Suite_Linux_Console) | Linux, счётные ядра без окон |
| [TMC Suite](https://github.com/klimov-kn/TMC_Suite) | Windows, Qt 6, 64 бита |
| [TMC Suite для macOS](https://github.com/klimov-kn/TMC_Suite_MacOS) | macOS, универсальная сборка для Apple Silicon и Intel |

## Документация

Документация на русском и английском — руководства, справочник языка `.tpl`, описание кода и инструкция
по сборке — опубликована на сайте проекта [www.tamic.ru](https://www.tamic.ru). Комментарии в исходном коде
ссылаются на соответствующие страницы. Эта версия:
[Linux с графическим интерфейсом](https://www.tamic.ru/docs/platforms/linux-gui.html).

Дефекты и вопросы: [Issues](../../issues).

## Автор и ссылки

- **Автор:** К. Н. Климов
- **Сайт:** [www.tamic.ru](https://www.tamic.ru)

## Лицензия

[Apache License 2.0](LICENSE). См. также [`NOTICE`](NOTICE).
