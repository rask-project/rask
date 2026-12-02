#pragma once

#include <QObject>

class TestStatusBar : public QObject
{
    Q_OBJECT
private slots:
    void notifiesOnlyOnChange();
};
