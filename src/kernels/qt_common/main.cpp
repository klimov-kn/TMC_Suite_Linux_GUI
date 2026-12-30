// Точка входа оболочек счётных ядер PlanarRT_H и PlanarRT_X.
//
// Программа собрана из двух слоёв: расчёт, работа с файлами задания и счёт в
// отдельном потоке взяты из Windows-версии без изменений, интерфейс — Qt 6.
//
// Файл общий для обеих программ: чем они отличаются, собрано в planrt_app.h.

/// @file main.cpp
/// @brief Точка входа PlanarRT_H и PlanarRT_X: настройки, ключи командной строки, главное окно, пакетный режим, код возврата.
///
/// Часть модуля «Оболочка счётного ядра». Заменяет `InitInstance`/`ExitInstance`
/// MFC-версии. Порядок: `QApplication`, имя программы и файл
/// настроек, тема, программы просмотра по умолчанию, выбор CPU/GPU, разбор ключей
/// (`Set_CommandLine_Flags`), главное окно, проверка задания в пакетном режиме,
/// открытие задания, цикл событий, код возврата 0/1/2/3.
/// @see https://www.tamic.ru/docs/code/kernel-shell.html#startup
#include "tmccompute.h"
#include "programtext.h"
#include <QFileInfo>
#include <QApplication>

#include "mainwindow.h"
#include "planrt_app.h"

// Заголовки общего слоя интерфейса — при снятой подмене CScrollView
// (см. planrt_prelude.h); дальше подмена нужна снова, её ждут заголовки
// Windows-версии.
#undef CScrollView
#include "theme.h"
/// Подмена базового класса вида снова включена (см. `planrt_prelude.h`): её ждут заголовки ядра.
#define CScrollView TmcPlanRtScrollView

#include "tmc_mfc_doc.h"
#include "resource.h"
#include "Pl_iofor.h"

#include <QRegularExpression>
#include <QStandardPaths>

#include "kernellink.h"
#include "viewerpath.h"
#include <QTimer>

// Программы просмотра по умолчанию — программы пакета, как их прописывал
// установщик MFC-версии (installer/TMC_Suite.iss: ExternViewerName -> TMCROS,
// ExternFieldViewerName -> FieldView, ExternSmatrixViewerName -> TMCGROUT,
// ExternDirectPatViewerName -> TMC_DN). Без этих записей ядро берёт свои
// встроенные значения: «winword.exe» для сигнала и поля, а для S-матрицы и ДН
// склеивает папку задания с именем без разделителя («…\taskTMCGROUT.EXE»), и
// кнопки просмотра не открывают ничего (L-3, Т-18; так же сделано в Linux-версии).
//
// Запись не трогается, если в ней указана существующая чужая программа (человек выбрал
// свою в Config -> Viewer). Заменяются пустые, «winword.exe»/«notepad.exe», пути
// к несуществующим файлам и та же программа пакета из другой папки (viewerpath.h). Имена ключей — из PlanRT_HDoc.h (раздел
// PLANRT_H_RAZDEL_INI общий для H и X).
/// @brief Записывает в настройки программы пакета вместо негодных значений просмотрщиков и редактора.
///
/// Для ключей ExternViewerName (TMCROS), ExternFieldViewerName (FieldView),
/// ExternSmatrixViewerName (TMCGROUT), ExternDirectPatViewerName (TMC_DN): значение
/// считается негодным, если оно пустое, «winword»/«notepad» или указывает на
/// несуществующий файл; тогда пишется путь к программе пакета из папки ядра (если
/// она там есть).
/// @see https://www.tamic.ru/docs/code/kernel-shell.html#viewers
static void seedViewerDefaults()
{
    static const struct { const char *key; const char *program; } kViewers[] = {
        { "ExternViewerName",          "tmcros"    },
        { "ExternFieldViewerName",     "fieldview" },
        { "ExternSmatrixViewerName",   "tmcgrout"  },
        { "ExternDirectPatViewerName", "tmc_dn"    },
    };
    const char *section = "PlanRT_H Config";
    const QString dir = QCoreApplication::applicationDirPath();
    for (const auto &v : kViewers) {
        const CString stored = AfxGetApp()->GetProfileString(section, v.key, "");
        const QString value = tmcui::fromProgram(stored);
        const QString program = packageViewer(value, dir, QLatin1String(v.program));
        if (!program.isEmpty())
            AfxGetApp()->WriteProfileString(section, v.key, program.toLocal8Bit().constData());
    }
}

/// @brief Запускает программу.
/// @param[in] argc число доводов командной строки.
/// @param[in] argv доводы: файл задания .tpl и ключи `/Ar`, `/Arb`, `/d`, `/Time`, `/GPU[:n]`, `/CPU`
///                 (через `-`; `/` понимается, если файла с таким именем нет).
/// @return Код расчёта: 0 — всё посчитано, 1 — ошибка задания, 2 — ошибка расчёта, 3 — остановлено.
/// @see https://www.tamic.ru/docs/code/kernel-shell.html#command-line
int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    QApplication::setApplicationName(QString::fromLatin1(TmcPlanRtApp().appName));
    QApplication::setOrganizationName(QStringLiteral("TMC Suite"));

    // Настройки программы (внешние просмотрщики, форматы вывода, мелодии) на
    // Windows лежали в реестре; здесь — в ~/.config/TMC_Suite/<программа>.conf.
    CWinApp::SetAppName(TmcPlanRtApp().appName);

    theme::setProgram(QString::fromLatin1(TmcPlanRtApp().appName).toLower());   // planarrt_h / planarrt_x
    theme::apply();

    // Ключи режима разбираются так же, как в Windows-версии: тем же кодом и по
    // всей командной строке целиком (в MFC это было theApp.m_lpCmdLine).
    QStringList tail = QApplication::arguments();
    if (!tail.isEmpty())
        tail.removeFirst();
    // `--run` (21.12.2026): открыть задание и сразу считать, окно не закрывать — так ядро
    // запускает кнопка «Рассчитать в ядре» TPL Designer. Ключ разбирается здесь, а не в
    // Set_CommandLine_Flags: расчётный код его не знает и знать не должен.
    const bool runOnOpen = tail.removeAll(QString::fromLatin1(kernellink::kRunOption)) > 0;
    int onlyStep = 0;
    for (int i = int(tail.size()) - 1; i >= 0; --i)
        if (tail[i].startsWith(QLatin1String(kernellink::kStepOption)))
            onlyStep = tail.takeAt(i).mid(int(qstrlen(kernellink::kStepOption))).toInt();
    // Расчёт на видеокарте по настройке «Config -> Compute (GPU)»: ставит или
    // снимает TMC_GPU до первого расчёта (ключи /GPU и /CPU главнее настройки).
    tmcApplyComputeSettings(tail);

    // QApplication::arguments() уже без кавычек: довод с пробелами берётся в
    // кавычки снова, иначе слово из пути («k -Arb x\demo.tpl») ядро приняло бы
    // за ключ — правка А-15 считает ключом только слово вне кавычек (Т-10).
    QStringList quoted;
    for (const QString &arg : tail)
        quoted << ((arg.contains(QLatin1Char(' ')) || arg.contains(QLatin1Char('\t')))
                       ? QLatin1Char('"') + arg + QLatin1Char('"') : arg);
    QByteArray cmdLine = quoted.join(QLatin1Char(' ')).toLocal8Bit();
    cmdLine.append('\0');
    Set_CommandLine_Flags(cmdLine.data());
    if (!IsAutoRun())   // пакетному расчёту просмотрщики не нужны, и настройки человека он не меняет
        seedViewerDefaults();

    MainWindow window;
    window.show();
    // Главное окно для закрытия после пакетного расчёта (в MFC — InitInstance).
    SetRunMainWnd(reinterpret_cast<HWND>(&window));

    // Файл задания — первый довод, не являющийся ключом. Ключи пишутся через
    // дефис. Косая черта (/Arb) тоже понимается, как в версии для Windows, но на
    // Linux с неё начинается любой полный путь: такой довод считается ключом,
    // только если совпадает с именем ключа и файла с этим именем нет.
    QString taskFile;
    for (const QString &arg : tail) {
        if (arg.startsWith(QLatin1Char('-')))
            continue;
        if (arg.startsWith(QLatin1Char('/'))) {
            static const QRegularExpression kKey(
                QStringLiteral("^/(Ar|Arb|d|Time|CPU|GPU([:=][0-9]+)?)$"),
                QRegularExpression::CaseInsensitiveOption);
            if (kKey.match(arg).hasMatch() && !QFileInfo::exists(arg))
                continue;
        }
        taskFile = arg;
        break;
    }

    // Пакетный режим (-Ar, -Arb), как InitInstance MFC-версии: задание должно
    // быть указано и существовать, иначе выход с кодом 1 без окон.
    if (IsAutoRun()) {
        if (taskFile.isEmpty()) {
            ConsolePrint("ERROR: no .tpl file in the command line");
            SetRunExitCode(TMC_EXIT_TPL_ERROR);
            ConsoleReportResult();
            return GetRunExitCode();
        }
        if (!QFileInfo(taskFile).isFile()) {
            ConsolePrint("ERROR: can't open file %s", taskFile.toLocal8Bit().constData());
            SetRunExitCode(TMC_EXIT_TPL_ERROR);
            ConsoleReportResult();
            return GetRunExitCode();
        }
        ConsolePrint("File: %s", taskFile.toLocal8Bit().constData());
    }
    if (!taskFile.isEmpty()) {
        window.openDocument(taskFile);
        if (onlyStep > 0 && !IsAutoRun())
            QTimer::singleShot(0, &window, [&window, onlyStep] { window.runStepWithFields(onlyStep); });
        else if (runOnOpen && !IsAutoRun())
            QTimer::singleShot(0, &window, [&window] { window.runActiveDocument(); });
    }

    // Код завершения — как у MFC-версии (ExitInstance): 0 — всё посчитано,
    // 1 — ошибка задания, 2 — ошибка расчёта, 3 — остановлено.
    (void)app.exec();
    return GetRunExitCode();
}
