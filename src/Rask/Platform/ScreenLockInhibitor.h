#pragma once

#include <Rask/Platform/raskplatform_export.h>

#include <QString>
#include <QtGlobal>

#include <optional>

namespace rask
{

// Keeps the display awake for as long as it exists: an IOPM assertion on
// macOS, FLAG_KEEP_SCREEN_ON on the activity's window on Android, and the
// org.freedesktop.ScreenSaver and xdg-desktop-portal inhibitors over D-Bus on
// Linux (X11 and Wayland). Hold one in a std::optional while the app needs
// the screen on. `reason` is what the system shows for it, where it does.
class RASK_PLATFORM_EXPORT ScreenLockInhibitor
{
public:
    explicit ScreenLockInhibitor(const QString &reason);
    ~ScreenLockInhibitor();
    Q_DISABLE_COPY_MOVE(ScreenLockInhibitor)

private:
#ifdef Q_OS_MACOS
    quint32 m_assertionId{0};
#elif defined(Q_OS_LINUX) && !defined(Q_OS_ANDROID)
    QString m_portalRequest;
    std::optional<quint32> m_screenSaverCookie;
#endif
};

} // namespace rask
