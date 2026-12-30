# TMC Suite для Linux: шесть библиотек, ядра PlanarRT_H и PlanarRT_X, вьюверы, FieldView, TPL Designer.
#
# Код расчёта — тот же, что у версии для Windows: формулы, константы и форматы файлов совпадают
# байт в байт. Сборка: https://www.tamic.ru/docs/platforms/linux-gui.html#build
#
# Сборка (g++ 13, Qt 6.11, OpenCASCADE): build/build_linux.sh
# Программы — dist/linux-x86-64/bin, библиотеки — dist/linux-x86-64/lib, промежуточные файлы — build/obj.

cmake_minimum_required(VERSION 3.22)

project(TMC_Suite_Linux_GUI
        VERSION 2.2.0
        DESCRIPTION "TMC Suite для Linux с графическим интерфейсом (Qt 6)"
        LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Программы и библиотеки — в dist/linux-x86-64; промежуточные файлы — в build/obj.
if(NOT DEFINED TMC_OUT)
  set(TMC_OUT ${CMAKE_SOURCE_DIR}/dist/linux-x86-64)
endif()
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${TMC_OUT}/bin)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${TMC_OUT}/lib)

# --- Арифметика с плавающей точкой -------------------------------------------
# g++ по умолчанию имеет право объединять умножение со сложением в одну операцию
# (FMA). Результат при этом чуть точнее, но ОТЛИЧАЕТСЯ в последних битах от того,
# что считала версия для Windows: MSVC такого объединения не делает. Нам нужны
# совпадающие числа, а не более точные, поэтому объединение запрещаем.
# Это не изменение математики: формулы и порядок операций остаются прежними.
add_compile_options(-ffp-contract=off)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "Тип сборки" FORCE)
endif()

# Qt нужен только графическим программам. Библиотеки расчёта собираются и без
# него — это позволяет проверять счёт на машине, где Qt ещё не установлен.
option(TMC_BUILD_GUI "Собирать графические программы (требуется Qt 6)" ON)

if(TMC_BUILD_GUI)
  find_package(Qt6 6.6 QUIET COMPONENTS Core Gui Widgets OpenGLWidgets PrintSupport)
  if(NOT Qt6_FOUND)
    message(WARNING
      "Qt 6 не найден — графические программы собираться не будут. "
      "Укажите CMAKE_PREFIX_PATH.")
    set(TMC_BUILD_GUI OFF)
  else()
    message(STATUS "Qt ${Qt6_VERSION}")
    set(CMAKE_AUTOMOC ON)
    set(CMAKE_AUTOUIC ON)
    set(CMAKE_AUTORCC ON)
  endif()
endif()

add_subdirectory(src)

# Проверки программ (tests/qt) — те же, что у версии для Windows: только по запросу, в поставку не входят.
option(TMC_BUILD_TESTS "Собирать проверки (tests/qt)" OFF)
if(TMC_BUILD_TESTS AND TMC_BUILD_GUI)
  enable_testing()
  add_subdirectory(tests/qt)
endif()

message(STATUS "TMC Suite ${PROJECT_VERSION}: тип сборки ${CMAKE_BUILD_TYPE}, "
               "GUI=${TMC_BUILD_GUI}")
