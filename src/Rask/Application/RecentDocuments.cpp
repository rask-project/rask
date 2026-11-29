#include "RecentDocuments.h"

#include "MacRecentDocuments_p.h"

#include <QFileInfo>
#include <QSettings>

namespace rask
{

namespace
{

const QString filesKey{QStringLiteral("recentDocuments")};

// A local folder, or a URL kept with a trailing slash (an app's own, such as a host's folder).
bool isFolder(const QString &path)
{
    return path.endsWith(QLatin1Char('/')) || (path.startsWith(QLatin1Char('/')) && QFileInfo{path}.isDir());
}

// Past the newest `maximumCount` files; folders are all kept.
void dropOldFiles(QStringList &paths)
{
    qsizetype files{0};
    const auto pastTheNewest{[&files](const QString &path) {
        return !isFolder(path) && ++files > RecentDocuments::maximumCount;
    }};
    paths.removeIf(pastTheNewest);
}

// The system's list (the Dock's menu) takes local folders only.
void showFolders(const QStringList &paths)
{
    QStringList folders;
    std::ranges::copy_if(paths, std::back_inserter(folders), [](const QString &path) {
        return path.startsWith(QLatin1Char('/')) && isFolder(path);
    });
    macrecent::replace(folders);
}

} // namespace

RecentDocuments::RecentDocuments(QObject *parent) : QObject(parent)
{
    // Drops the files an earlier version gave it.
    showFolders(QSettings{}.value(filesKey).toStringList());
}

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
    dropOldFiles(paths);
    QSettings{}.setValue(filesKey, paths);
    if (file.isLocalFile() && isFolder(path)) {
        showFolders(paths);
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
    showFolders(paths);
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
