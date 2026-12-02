#pragma once

#include <Rask/Application/raskapplication_export.h>

#include <QObject>
#include <QtQmlIntegration/qqmlintegration.h>

namespace rask
{

// What macOS adds to the app's context menus (Qt's native ones: a QML Menu
// with Popup.Native) while the focus is in text: AutoFill, Services, Writing
// Tools. On by default, as the system has them; off, the menus show only the
// app's items (NSMenu.allowsContextMenuPlugIns, as Firefox sets it), from
// the next one shown. The menu bar is not touched.
class RASK_APPLICATION_EXPORT ContextMenus : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool systemItems READ systemItems WRITE setSystemItems NOTIFY systemItemsChanged)
public:
    explicit ContextMenus(QObject *parent = nullptr);

    [[nodiscard]] static bool systemItems() noexcept;
    void setSystemItems(bool shown);

signals:
    void systemItemsChanged();
};

} // namespace rask
