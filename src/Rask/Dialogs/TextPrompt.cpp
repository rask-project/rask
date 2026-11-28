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
    m_secure = secure ? 1U : 0U;
    emit secureChanged();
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
            .buttons = m_buttons,
        },
        secure(),
        [self](qint32 button, const QString &value) {
            if (self != nullptr) {
                emit self->finished(button, value);
            }
        }
    );
}

} // namespace rask
