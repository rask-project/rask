#pragma once

#include <Rask/Application/raskapplication_export.h>

#include <QList>
#include <QObject>
#include <QUrl>
#include <QtQmlIntegration/qqmlintegration.h>

namespace rask
{

// The documents opened lately, most recent first, for an "Open Recent" menu.
// Kept in QSettings (`recentDocuments`); the local folders are given to the
// system as well, which lists them in the Dock menu.
class RASK_APPLICATION_EXPORT RecentDocuments : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QList<QUrl> files READ files NOTIFY filesChanged)
public:
    explicit RecentDocuments(QObject *parent = nullptr);

    [[nodiscard]] static QList<QUrl> files();
    // Moves `file` to the top: a local file, or any other URL (an app's own,
    // such as ssh://); only local folders go to the system's list too. Keeps the
    // newest `maximumCount` files and every folder (a URL's ends with '/').
    Q_INVOKABLE void add(const QUrl &file);
    // Takes `file` off the list, and off the system's.
    Q_INVOKABLE void remove(const QUrl &file);
    Q_INVOKABLE void clear();

    static constexpr qsizetype maximumCount{10};

signals:
    void filesChanged();
};

} // namespace rask
