#include "ScreenLockInhibitor.h"

#ifdef Q_OS_MACOS
#include <IOKit/pwr_mgt/IOPMLib.h>

#include <memory>
#elifdef Q_OS_ANDROID
#include <QCoreApplication>
#include <QJniObject>
#include <QtCore/private/qjnihelpers_p.h>
#else
#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusReply>
#include <QVariantMap>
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

#elifdef Q_OS_ANDROID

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

#else

namespace
{
constexpr qint32 dbusTimeoutMs{2000};
constexpr quint32 portalInhibitIdle{8};

// KDE Plasma and most X11 desktops.
std::optional<quint32> inhibitScreenSaver(const QDBusConnection &bus, const QString &reason)
{
    QDBusMessage message{QDBusMessage::createMethodCall(
        QStringLiteral("org.freedesktop.ScreenSaver"),
        QStringLiteral("/org/freedesktop/ScreenSaver"),
        QStringLiteral("org.freedesktop.ScreenSaver"),
        QStringLiteral("Inhibit")
    )};
    message.setArguments({QCoreApplication::applicationName(), reason});
    const QDBusReply<quint32> reply{bus.call(message, QDBus::Block, dbusTimeoutMs)};
    if (!reply.isValid()) {
        return std::nullopt;
    }
    return reply.value();
}

// GNOME, Flatpak and any desktop with xdg-desktop-portal.
QString inhibitThroughPortal(const QDBusConnection &bus, const QString &reason)
{
    QDBusMessage message{QDBusMessage::createMethodCall(
        QStringLiteral("org.freedesktop.portal.Desktop"),
        QStringLiteral("/org/freedesktop/portal/desktop"),
        QStringLiteral("org.freedesktop.portal.Inhibit"),
        QStringLiteral("Inhibit")
    )};
    message.setArguments({QString(), portalInhibitIdle, QVariantMap{{QStringLiteral("reason"), reason}}});
    const QDBusReply<QDBusObjectPath> reply{bus.call(message, QDBus::Block, dbusTimeoutMs)};
    return reply.isValid() ? reply.value().path() : QString();
}
} // namespace

ScreenLockInhibitor::ScreenLockInhibitor(const QString &reason)
{
    const QDBusConnection bus{QDBusConnection::sessionBus()};
    if (!bus.isConnected()) {
        return;
    }
    m_screenSaverCookie = inhibitScreenSaver(bus, reason);
    m_portalRequest = inhibitThroughPortal(bus, reason);
}

ScreenLockInhibitor::~ScreenLockInhibitor()
{
    const QDBusConnection bus{QDBusConnection::sessionBus()};
    if (!bus.isConnected()) {
        return;
    }
    if (m_screenSaverCookie.has_value()) {
        QDBusMessage message{QDBusMessage::createMethodCall(
            QStringLiteral("org.freedesktop.ScreenSaver"),
            QStringLiteral("/org/freedesktop/ScreenSaver"),
            QStringLiteral("org.freedesktop.ScreenSaver"),
            QStringLiteral("UnInhibit")
        )};
        message.setArguments({*m_screenSaverCookie});
        bus.call(message, QDBus::Block, dbusTimeoutMs);
    }
    if (!m_portalRequest.isEmpty()) {
        const QDBusMessage message{QDBusMessage::createMethodCall(
            QStringLiteral("org.freedesktop.portal.Desktop"),
            m_portalRequest,
            QStringLiteral("org.freedesktop.portal.Request"),
            QStringLiteral("Close")
        )};
        bus.call(message, QDBus::Block, dbusTimeoutMs);
    }
}

#endif

} // namespace rask
