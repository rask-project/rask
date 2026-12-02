#include "ScreenLockInhibitor.h"

#ifdef Q_OS_MACOS
#include <IOKit/pwr_mgt/IOPMLib.h>

#include <memory>
#else
#include <QCoreApplication>
#include <QJniObject>
#include <QtCore/private/qjnihelpers_p.h>
#endif

namespace rask
{

#ifdef Q_OS_MACOS

namespace
{
struct CFStringDeleter {
    void operator()(CFStringRef string) const noexcept { CFRelease(string); }
};
} // namespace

ScreenLockInhibitor::ScreenLockInhibitor(const QString &reason)
{
    const std::unique_ptr<const __CFString, CFStringDeleter> name{reason.toCFString()};
    IOPMAssertionID assertionId{0};
    if (IOPMAssertionCreateWithName(
            kIOPMAssertPreventUserIdleDisplaySleep,
            kIOPMAssertionLevelOn,
            name.get(),
            &assertionId
        ) == kIOReturnSuccess) {
        m_assertionId = assertionId;
    }
}

ScreenLockInhibitor::~ScreenLockInhibitor()
{
    if (m_assertionId != 0) {
        IOPMAssertionRelease(m_assertionId);
    }
}

#else

namespace
{
void setKeepScreenOn(bool on)
{
    QNativeInterface::QAndroidApplication::runOnAndroidMainThread([on]() {
        const QJniObject activity{QtAndroidPrivate::activity()};
        const QJniObject window{activity.callObjectMethod("getWindow", "()Landroid/view/Window;")};
        if (!window.isValid()) {
            return;
        }
        const jint keepScreenOn{
            QJniObject::getStaticField<jint>("android/view/WindowManager$LayoutParams", "FLAG_KEEP_SCREEN_ON")
        };
        window.callMethod<void>(on ? "addFlags" : "clearFlags", "(I)V", keepScreenOn);
    });
}
} // namespace

ScreenLockInhibitor::ScreenLockInhibitor(const QString & /*reason*/)
{
    setKeepScreenOn(true);
}

ScreenLockInhibitor::~ScreenLockInhibitor()
{
    setKeepScreenOn(false);
}

#endif

} // namespace rask
