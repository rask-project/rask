#include "tst_statusbar.h"

#include <QSignalSpy>
#include <QTest>
#include <Rask/Platform/StatusBar.h>

void TestStatusBar::notifiesOnlyOnChange()
{
    rask::StatusBar statusBar;
    QVERIFY(!statusBar.light());
    const QSignalSpy spy{&statusBar, &rask::StatusBar::lightChanged};
    statusBar.setLight(true);
    statusBar.setLight(true);
    QCOMPARE(spy.count(), 1);
    QVERIFY(statusBar.light());
}

QTEST_GUILESS_MAIN(TestStatusBar)
