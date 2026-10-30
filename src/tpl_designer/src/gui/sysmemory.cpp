/// @file sysmemory.cpp
/// @brief Запрос объёма памяти у системы (`sysmem::query`).
///
/// Часть модуля «Редактор заданий TPL Designer», слой интерфейса. Единственный файл
/// `src/gui` с ветками по операционным системам.
/// @see https://www.tamic.ru/docs/code/tpl-designer.html#gui-memory
#include "sysmemory.h"

#  include <QFile>
#  include <QString>

namespace sysmem {

Info query()
{
    Info r;
    // Linux: MemAvailable — оценка ядра системы, сколько можно занять без подкачки.
    // MemFree для этого не годится: кэш страниц он считает занятым.
    QFile f(QStringLiteral("/proc/meminfo"));
    if (f.open(QIODevice::ReadOnly)) {
        double total = 0.0, avail = -1.0;
        const QList<QByteArray> lines = f.readAll().split('\n');
        for (const QByteArray &l : lines) {
            const QList<QByteArray> parts = l.simplified().split(' ');
            if (parts.size() < 2)
                continue;
            if (parts.at(0) == "MemTotal:")
                total = parts.at(1).toDouble() * 1024.0;
            else if (parts.at(0) == "MemAvailable:")
                avail = parts.at(1).toDouble() * 1024.0;
        }
        if (total > 0.0 && avail >= 0.0) {
            r.ok = true;
            r.total = total;
            r.available = avail;
        }
    }
    if (r.available > r.total)
        r.available = r.total;
    return r;
}

} // namespace sysmem
