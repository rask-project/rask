#include "tst_screenlockinhibitor.h"

#include <QTest>
#include <Rask/Platform/ScreenLockInhibitor.h>

#include <optional>

void TestScreenLockInhibitor::inhibitsWhileHeld()
{
    std::optional<rask::ScreenLockInhibitor> inhibitor;
    inhibitor.emplace(QStringLiteral("Testing"));
    QVERIFY(inhibitor.has_value());
    inhibitor.reset();
    inhibitor.emplace(QStringLiteral("Testing again"));
    QVERIFY(inhibitor.has_value());
}

QTEST_GUILESS_MAIN(TestScreenLockInhibitor)
