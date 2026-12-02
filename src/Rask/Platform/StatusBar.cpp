#include "StatusBar.h"

#ifdef Q_OS_ANDROID
#include <QCoreApplication>
#include <QJniObject>
#include <QtCore/private/qjnihelpers_p.h>
#endif

namespace rask
{

#ifdef Q_OS_ANDROID
namespace
{
constexpr qint32 insetsControllerSdk{30};

void applyLightStatusBar(bool light)
{
    QNativeInterface::QAndroidApplication::runOnAndroidMainThread([light]() {
        const QJniObject activity{QtAndroidPrivate::activity()};
        const QJniObject window{activity.callObjectMethod("getWindow", "()Landroid/view/Window;")};
        if (!window.isValid()) {
            return;
        }

        const qint32 sdk{QJniObject::getStaticField<jint>("android/os/Build$VERSION", "SDK_INT")};
        if (sdk >= insetsControllerSdk) {
            const QJniObject controller{
                window.callObjectMethod("getInsetsController", "()Landroid/view/WindowInsetsController;")
            };
            if (!controller.isValid()) {
                return;
            }
            const jint lightBars{
                QJniObject::getStaticField<jint>("android/view/WindowInsetsController", "APPEARANCE_LIGHT_STATUS_BARS")
            };
            controller.callMethod<void>("setSystemBarsAppearance", "(II)V", light ? lightBars : 0, lightBars);
            return;
        }

        const QJniObject decorView{window.callObjectMethod("getDecorView", "()Landroid/view/View;")};
        if (!decorView.isValid()) {
            return;
        }
        const jint lightFlag{QJniObject::getStaticField<jint>("android/view/View", "SYSTEM_UI_FLAG_LIGHT_STATUS_BAR")};
        const jint visibility{decorView.callMethod<jint>("getSystemUiVisibility", "()I")};
        decorView.callMethod<void>(
            "setSystemUiVisibility",
            "(I)V",
            light ? (visibility | lightFlag) : (visibility & ~lightFlag)
        );
    });
}
} // namespace
#endif

StatusBar::StatusBar(QObject *parent) : QObject(parent) {}

void StatusBar::setLight(bool light)
{
    if (StatusBar::light() == light) {
        return;
    }
    m_light = light ? 1U : 0U;
    emit lightChanged();
#ifdef Q_OS_ANDROID
    applyLightStatusBar(light);
#endif
}

} // namespace rask
