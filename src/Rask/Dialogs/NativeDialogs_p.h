#pragma once

#include <QString>
#include <QStringList>
#include <QWindow>

#include <functional>

// The native side of Rask.Dialogs (AppKit, NativeDialogs.mm).
namespace rask::nativedialogs
{

// The standard About panel. Empty strings keep the panel's defaults (the
// bundle's name, version and NSHumanReadableCopyright).
void showAboutPanel(const QString &applicationName, const QString &version, const QString &copyright);

// The "About Qt" alert: the Qt version in use, its licensing and the Qt logo.
void showAboutQt();

// An NSAlert; `done` gets the index of the chosen button. With a window it is a sheet on it and returns at once;
// otherwise it is app-modal and `done` runs before it returns.
void showAlert(
    QWindow const *window,
    qint32 style,
    const QString &text,
    const QString &informativeText,
    const QStringList &buttons,
    const std::function<void(qint32 button)> &done
);

struct Prompt {
    QString text;
    QString informativeText;
    QString placeholderText;
    // What the field starts with.
    QString value;
    QStringList buttons;
    // Several lines: the first one's characters counted against it, those past it tinted; 0: none.
    qint64 firstLineLimit{0};
};

// A line, a secure line, or several lines.
enum class Field : quint8 {
    Line,
    Secure,
    Lines
};

// An NSAlert with a text field: a line, a secure one (NSSecureTextField) or
// several (an NSTextView: Return breaks the line, ⌘Return is the first
// button); `done` gets the chosen button's index and the field's text. A
// sheet with a window, else app-modal, as showAlert().
void showTextPrompt(
    QWindow const *window,
    const Prompt &prompt,
    Field field,
    const std::function<void(qint32 button, const QString &value)> &done
);

} // namespace rask::nativedialogs
