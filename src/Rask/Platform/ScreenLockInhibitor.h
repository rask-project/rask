#pragma once

#include <Rask/Platform/raskplatform_export.h>

#include <QString>
#include <QtGlobal>

namespace rask
{

// Keeps the display awake for as long as it exists: an IOPM assertion on
// macOS (`reason` is what the system shows for it), FLAG_KEEP_SCREEN_ON on
// the activity's window on Android. Hold one in a std::optional while the app
// needs the screen on.
class RASK_PLATFORM_EXPORT ScreenLockInhibitor
{
public:
    explicit ScreenLockInhibitor(const QString &reason);
    ~ScreenLockInhibitor();
    Q_DISABLE_COPY_MOVE(ScreenLockInhibitor)

private:
#ifdef Q_OS_MACOS
    quint32 m_assertionId{0};
#endif
};

} // namespace rask
