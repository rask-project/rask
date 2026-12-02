#pragma once

#include <QObject>

class TestScreenLockInhibitor : public QObject
{
    Q_OBJECT
private slots:
    void inhibitsWhileHeld();
};
