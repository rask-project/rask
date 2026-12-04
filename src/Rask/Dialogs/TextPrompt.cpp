#include "TextPrompt.h"

#include "NativeDialogs_p.h"

namespace rask
{

TextPrompt::TextPrompt(QObject *parent) : QObject(parent) {}

void TextPrompt::setText(const QString &text)
{
    if (m_text == text) {
        return;
    }
    m_text = text;
    emit textChanged();
}

void TextPrompt::setInformativeText(const QString &informativeText)
{
    if (m_informativeText == informativeText) {
        return;
    }
    m_informativeText = informativeText;
    emit informativeTextChanged();
}

void TextPrompt::setPlaceholderText(const QString &placeholderText)
{
    if (m_placeholderText == placeholderText) {
        return;
    }
    m_placeholderText = placeholderText;
    emit placeholderTextChanged();
}

void TextPrompt::setSecure(bool secure)
{
    if (this->secure() == secure) {
        return;
    }
    m_flags = secure ? (m_flags | Secure) : (m_flags & ~Secure);
    emit secureChanged();
}

void TextPrompt::setMultiline(bool multiline)
{
    if (this->multiline() == multiline) {
        return;
    }
    m_flags = multiline ? (m_flags | Multiline) : (m_flags & ~Multiline);
    emit multilineChanged();
}

void TextPrompt::setFirstLineLimit(qint32 limit)
{
    if (m_firstLineLimit == limit) {
        return;
    }
    m_firstLineLimit = limit;
    emit firstLineLimitChanged();
}

void TextPrompt::setValue(const QString &value)
{
    if (m_value == value) {
        return;
    }
    m_value = value;
    emit valueChanged();
}

void TextPrompt::setButtons(const QStringList &buttons)
{
    if (m_buttons == buttons) {
        return;
    }
    m_buttons = buttons;
    emit buttonsChanged();
}

void TextPrompt::setWindow(QWindow *window)
{
    if (m_window == window) {
        return;
    }
    m_window = window;
    emit windowChanged();
}

void TextPrompt::open()
{
    // A sheet answers after this object may be gone.
    const QPointer<TextPrompt> self{this};
    nativedialogs::showTextPrompt(
        m_window,
        nativedialogs::Prompt{
            .text = m_text,
            .informativeText = m_informativeText,
            .placeholderText = m_placeholderText,
            .value = m_value,
            .buttons = m_buttons,
            .firstLineLimit = m_firstLineLimit,
        },
        multiline() ? nativedialogs::Field::Lines
                    : (secure() ? nativedialogs::Field::Secure : nativedialogs::Field::Line),
        [self](qint32 button, const QString &value) {
            if (self != nullptr) {
                emit self->finished(button, value);
            }
        }
    );
}

} // namespace rask
