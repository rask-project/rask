#pragma once

#include <Rask/Platform/raskplatform_export.h>

#include <QObject>
#include <QtQmlIntegration/qqmlintegration.h>

namespace rask
{

// The Android status bar's icons: dark over a light app (`light`), light
// otherwise. Nothing changes on other platforms.
class RASK_PLATFORM_EXPORT StatusBar : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool light READ light WRITE setLight NOTIFY lightChanged)
public:
    explicit StatusBar(QObject *parent = nullptr);

    [[nodiscard]] bool light() const noexcept { return m_light != 0U; }
    void setLight(bool light);

signals:
    void lightChanged();

private:
    // A full word: a bool would leave the object padded.
    quint64 m_light{0U};
};

} // namespace rask
