#pragma once

#include <Rask/Dialogs/raskdialogs_export.h>

#include <QObject>
#include <QPointer>
#include <QString>
#include <QStringList>
#include <QWindow>
#include <QtQmlIntegration/qqmlintegration.h>

namespace rask
{

// A native alert (NSAlert) asking for a line of text, in a secure field
// (bullets, no copying) with `secure`. With `window` it opens as a sheet on
// that window, otherwise app-modal. `finished(button, value)` reports the
// chosen button's index in `buttons` and what was typed; the value is not
// kept anywhere else.
class RASK_DIALOGS_EXPORT TextPrompt : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(QString informativeText READ informativeText WRITE setInformativeText NOTIFY informativeTextChanged)
    Q_PROPERTY(QString placeholderText READ placeholderText WRITE setPlaceholderText NOTIFY placeholderTextChanged)
    Q_PROPERTY(bool secure READ secure WRITE setSecure NOTIFY secureChanged)
    Q_PROPERTY(QStringList buttons READ buttons WRITE setButtons NOTIFY buttonsChanged)
    Q_PROPERTY(QWindow *window READ window WRITE setWindow NOTIFY windowChanged)
public:
    explicit TextPrompt(QObject *parent = nullptr);

    [[nodiscard]] QString text() const { return m_text; }
    void setText(const QString &text);
    [[nodiscard]] QString informativeText() const { return m_informativeText; }
    void setInformativeText(const QString &informativeText);
    [[nodiscard]] QString placeholderText() const { return m_placeholderText; }
    void setPlaceholderText(const QString &placeholderText);
    [[nodiscard]] bool secure() const noexcept { return m_secure != 0U; }
    void setSecure(bool secure);
    [[nodiscard]] QStringList buttons() const { return m_buttons; }
    void setButtons(const QStringList &buttons);
    [[nodiscard]] QWindow *window() const { return m_window; }
    void setWindow(QWindow *window);

    Q_INVOKABLE void open();

signals:
    void textChanged();
    void informativeTextChanged();
    void placeholderTextChanged();
    void secureChanged();
    void buttonsChanged();
    void windowChanged();
    void finished(qint32 button, const QString &value);

private:
    QPointer<QWindow> m_window;
    QString m_text;
    QString m_informativeText;
    QString m_placeholderText;
    QStringList m_buttons{QStringLiteral("OK"), QStringLiteral("Cancel")};
    // 64 bits, so the layout has no padding.
    quint64 m_secure{0U};
};

} // namespace rask
