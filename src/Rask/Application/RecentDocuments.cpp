#include "RecentDocuments.h"

#include "MacRecentDocuments_p.h"

#include <QSettings>

namespace rask
{

namespace
{

const QString filesKey{QStringLiteral("recentDocuments")};

} // namespace

RecentDocuments::RecentDocuments(QObject *parent) : QObject(parent) {}

QList<QUrl> RecentDocuments::files()
{
    const QStringList paths{QSettings{}.value(filesKey).toStringList()};
    QList<QUrl> urls;
    urls.reserve(paths.size());
    // A local file as its path (as kept before other URLs were), anything else as its URL.
    std::ranges::transform(paths, std::back_inserter(urls), [](const QString &path) {
        return path.startsWith(QLatin1Char('/')) ? QUrl::fromLocalFile(path) : QUrl{path};
    });
    return urls;
}

void RecentDocuments::add(const QUrl &file)
{
    if (file.isEmpty() || file.isRelative()) {
        return;
    }
    const QString path{file.isLocalFile() ? file.toLocalFile() : file.toString()};
    QStringList paths{QSettings{}.value(filesKey).toStringList()};
    if (!paths.isEmpty() && paths.first() == path) {
        return;
    }
    paths.removeAll(path);
    paths.prepend(path);
    if (paths.size() > maximumCount) {
        paths.resize(maximumCount);
    }
    QSettings{}.setValue(filesKey, paths);
    // The system's list (the Dock's menu) takes files only.
    if (file.isLocalFile()) {
        macrecent::note(path);
    }
    emit filesChanged();
}

void RecentDocuments::remove(const QUrl &file)
{
    const QString path{file.isLocalFile() ? file.toLocalFile() : file.toString()};
    QStringList paths{QSettings{}.value(filesKey).toStringList()};
    if (paths.removeAll(path) == 0) {
        return;
    }
    QSettings{}.setValue(filesKey, paths);
    emit filesChanged();
}

void RecentDocuments::clear()
{
    QSettings settings;
    if (!settings.contains(filesKey)) {
        return;
    }
    settings.remove(filesKey);
    macrecent::clear();
    emit filesChanged();
}

} // namespace rask
