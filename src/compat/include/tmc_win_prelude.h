// tmc_win_prelude.h — преамбула, которую CMake принудительно подставляет
// (-include) в начало каждого файла из MFC-версии при сборке под Linux.
//
// Зачем нужна. Исходники писались под MSVC, и часть вещей компилятор давал им
// «сам собой». На g++ их нет, но и трогать сами исходники ради этого нельзя:
// снимок MFC-версии должен оставаться копией Windows-версии байт в байт (кроме
// регистра имён в #include). Поэтому недостающее
// объявляется здесь, снаружи.
//
// Что даёт:
//   1. Слой MFC/win (CString, BOOL, far/near/fortran) — tmc_mfc.h.
//   2. Тип _complex. Под MSVC структура с полями .x/.y приходила из системного
//      CRT-заголовка legacy-API комплексных чисел, который подключался неявно;
//      в glibc такого нет. Объявление ниже дословно повторяет C-ветку самого
//      typedef.h (та же структура tag_complex с полями x и y типа _real),
//      поэтому раскладка в памяти и семантика совпадают с Windows.
//   3. Макросы __max/__min старого MSVC CRT — обычное тернарное сравнение.
//
// Ни одна формула и ни одна константа здесь не затрагиваются.

/// @file tmc_win_prelude.h
/// @brief Преамбула, подставляемая компилятором (`-include`) в каждый файл `MFC-версии`.
///
/// Часть модуля «Слой совместимости».
/// @see https://www.tamic.ru/docs/code/compat.html#headers
#pragma once


// Строки и win-типы (CString обязан оставаться тривиально копируемым — см. файл).
#include "tmc_mfc.h"

// typedef.h защищён #ifndef _TYPDEF_H, поэтому повторное включение из самих
// исходников ничего не меняет. Нужен он здесь ради типа _real: без него нечем
// объявить _complex.
#include <stdio.h>
#include <stdlib.h>
#include <strings.h>
#include <unistd.h>
#include <cmath>

#include <Typedef.h>

#ifndef __COMPLEX_DEFINED
  #define __COMPLEX_DEFINED

  /// Комплексное число старого CRT MSVC: `x` — вещественная часть, `y` — мнимая (тип `_real`).
  typedef struct tag_complex { _real x;
                               _real y; } _complex;   /* real and imaginary parts */

#endif

// --- Разделитель каталогов ---------------------------------------------------
// В Windows-версии он записан как обратный слэш. Файл задания, созданный на
// Windows, хранит относительные пути именно так, и его надо уметь прочитать;
// новые пути на Linux записываются прямым слэшем. Поэтому сравнения в коде
// заменяются на TMC_IS_SEP (принимает оба), а запись — на TMC_PATH_SEP.
// Замену делает средство импорта, сами исходники не редактируются вручную.
/// Разделитель каталогов при записи путей.
#ifndef TMC_PATH_SEP
    #define TMC_PATH_SEP  '/'
#endif
/// Проверяет, что символ `c` — разделитель каталогов (принимает оба вида).
#ifndef TMC_IS_SEP
  #define TMC_IS_SEP(c) ( ((c) == '/') || ((c) == '\\') )
#endif

/// @brief Приводит разделители каталогов в имени файла из задания к `/`.
///
/// Задания пишут и на Windows: `#include inc\def.h`, `FILE res\wg`, `[sig\s]`. Здесь `\` — обычный
/// знак имени: без замены файл не находится, а результат ложится в файл с именем `res\wg.t`.
/// Зовётся там, где имя прочитано из задания: дальше путь годится и для `remove`, и для программ просмотра.
/// @param[in,out] s  имя файла
inline void TmcFixSep( char *s )
{
	for( ; ( s != 0 )&&( *s != '\0' ); s++ ) if( *s == '\\' ) *s = TMC_PATH_SEP;
}

// __max/__min — макросы старого MSVC CRT (<stdlib.h> под _WIN32). В стандартной
// библиотеке g++ их нет, семантика идентична тернарному сравнению.
/// Наибольшее из двух значений (макрос старого CRT MSVC).
#ifndef __max
  #define __max(a,b) ( (a) > (b) ? (a) : (b) )
#endif
/// Наименьшее из двух значений (макрос старого CRT MSVC).
#ifndef __min
  #define __min(a,b) ( (a) < (b) ? (a) : (b) )
#endif

// Функции MSVC CRT под другими именами в glibc.
#ifndef _snprintf
/// Запись в буфер с ограничением. При усечении `snprintf` тоже ставит конечный ноль, MSVC — нет.
#define _snprintf snprintf
#endif
#ifndef _vsnprintf
/// То же со списком доводов. MSVC при усечении вернёт -1, glibc — нужную длину; код проверяет оба случая.
#define _vsnprintf vsnprintf
#endif
#ifndef _atoi64
/// Строка -> 64-битное целое.
#define _atoi64(s) atoll(s)
#endif
#ifndef _strnicmp
/// Сравнение строк без учёта регистра, не длиннее заданного.
#define _strnicmp strncasecmp
#endif
#ifndef _stricmp
/// Сравнение строк без учёта регистра.
#define _stricmp strcasecmp
#endif
#ifndef _getpid
/// Номер процесса (`<process.h>` MSVC): входит в имя временного файла макросов.
#define _getpid getpid
#endif
#ifndef _access
/// Проверка доступа к файлу (`<io.h>` MSVC).
#define _access access
#endif
#ifndef _finite
/// Проверка, что число конечно (`<float.h>` MSVC).
#define _finite(x) std::isfinite(x)
#endif
#ifndef __int64
/// 64-битное целое MSVC.
#define __int64 long long
#endif
