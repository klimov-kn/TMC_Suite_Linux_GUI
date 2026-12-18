# История изменений / Changelog

Все заметные изменения фиксируются в этом файле.

Формат основан на [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/),
нумерация версий — по [Semantic Versioning](https://semver.org/lang/ru/).

---

## [2.1.0] — 2026-12-18

Перенесены изменения версии для Windows 5.1 ([перечень дефектов
190–205](https://github.com/klimov-kn/TMC_Suite/issues/24)); исправлены пути с обратной косой чертой и ошибка при
закрытии ядер.

### Добавлено
- **TPL Designer:** раздел библиотеки «Комплекты из роликов» — 15 наборов заданий с паспортом, картинками и сценарием
  `run_all.sh`, который считает весь набор.
- **TPL Designer:** своя огибающая сигнала `Amp(t, f)`; таблица «ε по частотам» для многошаговых заданий.

### Исправлено
- **Ядра:** две стенки `MAGNETIC`, которые соприкасаются или перекрываются, считаются как одна стенка. Раньше фаза
  отражения в общем углу была неверна, часть расчётов расходилась. **Задания с несколькими соприкасающимися стенками
  нужно пересчитать** (дефект 191 версии для Windows).
- **Ядра, TMCROS:** поправка многочастотной S-матрицы учитывает среду порта: диэлектрик, плазму, подмагниченную плазму,
  параметр W, плоскую волну (дефект 190 версии для Windows).
- **Ядра:** в пакетном режиме полоса хода идёт по всем шагам задания (дефект 192).
- **Ядра:** кнопка «Вывод топологии» переключается и во время счёта (дефект 205).
- **Ядра:** при закрытии окна память расчётного потока освобождалась неверно; изредка программа падала уже после
  окончания расчёта, и пакетный запуск получал неверный код возврата.
- **FieldView:** при `X_MIN` или `Y_MIN`, не равных нулю, контуры топологии совпадают с полем (дефект 194).
- **TPL Designer:** дефекты 196–204 версии для Windows: тип волны у пассивного входа, ввод окна снятия S-матрицы, панель
  прямоугольника в X-моде, колесо мыши над полями чисел, тонкие прямоугольники у края области, задания с разной ε по
  шагам, предупреждение о тонкой магнитной стенке, выделение входа в списке.
- **Пути с обратной косой чертой в задании.** `#include inc\def.h`, файл сигнала `[inc\s]`, таблица ε и имя результата
  `FILE res\wg` работают так же, как в Windows; регистр букв в именах папок не важен. Раньше `#include` и сигнал не
  открывались, а результат молча записывался в файл с косой чертой в имени.
- Полный путь к файлу сигнала (`[/home/…]`) больше не дополняется папкой задания.
- **TPL Designer:** задание с `#include` через обратную косую черту открывается.

### Совместимость
- 56 проверочных заданий на процессоре: коды возврата те же, что у Windows-версии 5.1, файлы совпадают побайтно или до
  последних разрядов. 24 задания на OpenCL через pocl совпадают с расчётом на процессоре; на настоящей видеокарте под
  Linux версия не запускалась.

### English

The version follows the Windows edition 5.1.

**Added:** TPL Designer — the “Kits from videos” section with 15 sets of tasks, own signal envelope `Amp(t, f)`, an “ε
by frequency” table.

**Fixed:** touching and overlapping `MAGNETIC` walls are computed as one wall — **recompute the tasks with several
touching walls** (defect 191 of the Windows edition); the multi-frequency S-matrix correction takes the port medium
into account (190); the batch progress bar covers all steps (192); topology output can be switched during a
calculation (205); FieldView contours match the field when `X_MIN` or `Y_MIN` is not zero (194); TPL Designer defects
196–204; a rare crash when a kernel window was closed after a calculation; backslash paths in tasks work (`#include`,
signal files, ε tables, result names), in any letter case of the folder names; a full path to a signal file is no
longer prefixed with the task folder.

**Compatibility:** 56 test tasks match the Windows edition 5.1. Not run on a real video card under Linux yet.

---

## [2.0.0] — 2026-10-30

Версия приведена к Windows-версии 5.0: тот же расчётный код, те же окна, панели и значки.
Перечень дефектов — в карточках [Issues](https://github.com/klimov-kn/TMC_Suite_Linux_GUI/issues).

### Добавлено
- Интерфейс Windows-версии 5.0: тёмная тема, шрифты Inter и JetBrains Mono, новые значки программ и панелей,
  индикаторы на кнопках (зелёный — включено или запущено), значки в меню, окно выбора цвета, единое окно
  «О программе», выбор языка (русский, английский).
- Расчёт на видеокарте (OpenCL 1.2, NVIDIA и AMD): окно «Настройки → Вычисления», ключи `-GPU`, `-GPU:n`, `-CPU`.
- Многочастотный расчёт и падающая волна из файла, диаграмма направленности по границе, блоки больше 2³¹ узлов,
  ускоренное заполнение ε в несколько потоков.
- Замер времени расчёта: ключ `-Time`, кнопка «Calc. time…», отчёт `<задание>.timing_H_linux64.txt`.
- TPL Designer в составе пакета: «Файл → Создать» (Ctrl+N) в ядре открывает его.
- FieldView на Qt RHI: тот же вид, что в Windows, история кадров, слежение за расчётом.
- Поставка: установщик `.deb`, архив `.tar.gz`, образ `.AppImage`. В каждой Qt 6, OpenCASCADE, образцы заданий и
  руководство пользователя на русском и английском.

### Исправлено
- Все исправления ядер, библиотек и вьюверов Windows-версии по аудиту и ответам автора: физическая модель, порты,
  поглотитель, S-матрица, разбор заданий.
- Потоки текстовых файлов доводят запись до диска при `fflush`: задания с диаграммой направленности не падали на
  чтении `.t` («Can't read time»).
- Форматы `%I64d` в отчётах на glibc, поиск и запуск внешнего редактора, отчёт о неудачном запуске программы.
- Пакетный режим возвращает те же коды, что Windows-версия (0, 1, 2, 3), и пишет ход расчёта в терминал.

### Изменено
- Код разложен так же, как в Windows-версии; номера версий Linux идут отдельно: 2.0 соответствует Windows 5.0.
- Программы ставятся в `/opt/tmc-suite`. Команды прежние.

### Удалено
- Ветки кода для Windows и macOS, наследие DOS и Windows 95, отладочные средства MFC, метки ClassWizard, мёртвый код,
  файлы вне сборки: 426 файлов кода вместо 550.
- Из репозитория убраны папки `docs`, `samples`, `tests`, `tools`: документация — на сайте
  [www.tamic.ru](https://www.tamic.ru), руководство — в поставках.

### Совместимость
- 45 проверочных заданий на процессоре: коды возврата те же, текстовые файлы совпадают с Windows-версией 5.0 до
  последних разрядов, двоичные файлы полей — до последних битов.
- Те же 45 заданий на OpenCL через pocl совпадают с расчётом на процессоре. На настоящей видеокарте под Linux версия
  не запускалась.

### English

The version follows the Windows edition 5.0: the same computational code, windows, toolbars and icons. **Added:**
the Windows 5.0 interface, calculation on a video card (OpenCL 1.2), multi-frequency calculation, radiation patterns
over the border, blocks above 2³¹ nodes, faster ε filling, the `-Time` report, TPL Designer in the package, FieldView on
Qt RHI, three deliveries (`.deb`, `.tar.gz`, `.AppImage`) with the user manual in Russian and English. **Fixed:** all
fixes of the Windows edition; `fflush` of text streams reaches the disk; `%I64d` on glibc; finding an external editor;
batch exit codes 0, 1, 2, 3. **Removed:** Windows and macOS code branches, DOS and Windows 95 legacy, dead code, files
outside the build (426 code files instead of 550); the `docs`, `samples`, `tests` and `tools` folders: documentation is
on [www.tamic.ru](https://www.tamic.ru), the manual is in the deliveries. **Compatibility:** 45 test tasks match the
Windows edition 5.0; the same tasks on OpenCL through pocl match the processor. Not run on a real video card under
Linux yet.

---

## [1.0.0]

Первая версия: перенос шести программ пакета на Linux и Qt 6.

### Добавлено
- TMC Suite для Linux (графические программы).
- Документация: установка, руководство пользователя, работа без окон,
  описание архитектуры и сборки.
- Окно «О программе» с номером версии, названием системы и ссылками на
  руководство пользователя и сайт проекта.

### Совместимость
- Файлы заданий и результатов общие с Windows-версией пакета: задание,
  посчитанное на одной системе, открывается на другой.
- Формулы, константы и порядок вычислений не менялись: перенос затронул
  только слой, отделяющий расчёт от системы.
