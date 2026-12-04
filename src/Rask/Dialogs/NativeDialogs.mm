#import <AppKit/AppKit.h>

#include "NativeDialogs_p.h"

#include <QFile>
#include <QGuiApplication>

#include <algorithm>
#include <bit>

namespace
{

NSWindow *nsWindow(QWindow const *window)
{
    if (window == nullptr || window->handle() == nullptr || QGuiApplication::platformName() != QLatin1String("cocoa")) {
        return nil;
    }
    NSView *const view{(__bridge NSView *) std::bit_cast<void *>(window->winId())};
    return [view window];
}

NSImage *imageFromResource(const QString &path)
{
    QFile file{path};
    if (!file.open(QIODevice::ReadOnly)) {
        return nil;
    }
    const QByteArray bytes{file.readAll()};
    return [[NSImage alloc] initWithData:bytes.toNSData()];
}

NSAlertStyle alertStyle(qint32 style)
{
    switch (style) {
    case 1:
        return NSAlertStyleWarning;
    case 2:
        return NSAlertStyleCritical;
    default:
        return NSAlertStyleInformational;
    }
}

qint32 buttonIndex(NSModalResponse response)
{
    return static_cast<qint32>(response - NSAlertFirstButtonReturn);
}

// The first line's length shown in `count` ("54/50"), the characters past `limit` tinted.
void countFirstLine(NSTextView *text, NSTextField *count, NSUInteger limit)
{
    NSString *const string{[text string]};
    NSUInteger end{0};
    [string getLineStart:nil end:nil contentsEnd:&end forRange:NSMakeRange(0, 0)];
    NSLayoutManager *const layout{[text layoutManager]};
    [layout removeTemporaryAttribute:NSForegroundColorAttributeName forCharacterRange:NSMakeRange(0, [string length])];
    const bool over{end > limit};
    if (over) {
        [layout addTemporaryAttribute:NSForegroundColorAttributeName
                                value:[NSColor systemOrangeColor]
                    forCharacterRange:NSMakeRange(limit, end - limit)];
    }
    [count setStringValue:[NSString stringWithFormat:@"%lu/%lu",
                                                     static_cast<unsigned long>(end),
                                                     static_cast<unsigned long>(limit)]];
    [count setTextColor:over ? [NSColor systemOrangeColor] : [NSColor secondaryLabelColor]];
}

// Under `scroll` (the text), its first line's count against `limit`, as it changes; the accessory view.
NSView *withFirstLineCount(NSScrollView *scroll, NSTextView *text, NSUInteger limit, id __strong *observer)
{
    constexpr CGFloat countHeight{18};
    const NSRect frame{[scroll frame]};
    const NSRect boxFrame{NSMakeRect(0, 0, frame.size.width, frame.size.height + countHeight)};
    NSView *const box{[[NSView alloc] initWithFrame:boxFrame]};
    [scroll setFrameOrigin:NSMakePoint(0, countHeight)];
    NSTextField *const count{[NSTextField labelWithString:@""]};
    [count setFont:[NSFont monospacedDigitSystemFontOfSize:[NSFont smallSystemFontSize] weight:NSFontWeightRegular]];
    [count setAlignment:NSTextAlignmentRight];
    [count setFrame:NSMakeRect(0, 0, frame.size.width, countHeight - 2)];
    [box addSubview:scroll];
    [box addSubview:count];
    countFirstLine(text, count, limit);
    *observer = [[NSNotificationCenter defaultCenter] addObserverForName:NSTextDidChangeNotification
                                                                  object:text
                                                                   queue:nil
                                                              usingBlock:^(NSNotification *) {
                                                                countFirstLine(text, count, limit);
                                                              }];
    return box;
}

} // namespace

namespace rask::nativedialogs
{

void showAboutPanel(const QString &applicationName, const QString &version, const QString &copyright)
{
    NSMutableDictionary<NSAboutPanelOptionKey, id> *const options{[NSMutableDictionary dictionary]};
    if (!applicationName.isEmpty()) {
        options[NSAboutPanelOptionApplicationName] = applicationName.toNSString();
    }
    if (!version.isEmpty()) {
        // The panel shows "Version <ApplicationVersion> (<Version>)"; one string reads better.
        options[NSAboutPanelOptionApplicationVersion] = version.toNSString();
        options[NSAboutPanelOptionVersion] = @"";
    }
    if (!copyright.isEmpty()) {
        options[@"Copyright"] = copyright.toNSString();
    }
    [NSApp activateIgnoringOtherApps:YES];
    [NSApp orderFrontStandardAboutPanelWithOptions:options];
}

void showAboutQt()
{
    NSAlert *const alert{[[NSAlert alloc] init]};
    [alert setAlertStyle:NSAlertStyleInformational];
    [alert setMessageText:@"About Qt"];
    [alert setInformativeText:
               [NSString stringWithFormat:
                             @"This program uses Qt version %s.\n\n"
                             @"Qt is a C++ toolkit for cross-platform application development.\n\n"
                             @"Qt provides single-source portability across major desktop, embedded, and mobile "
                             @"platforms.\n\n"
                             @"Qt is available under commercial and GNU (L)GPL licenses. See https://qt.io/licensing "
                             @"for details.\n\n"
                             @"Copyright © The Qt Company Ltd. and other contributors.\n"
                             @"Qt and the Qt logo are trademarks of The Qt Company Ltd.\n"
                             @"Qt is developed as an open source project. See https://qt.io for more information.",
                             qVersion()]];
    NSImage *const logo{imageFromResource(QStringLiteral(":/qt/qml/Rask/Dialogs/qtlogo-64.png"))};
    if (logo != nil) {
        [alert setIcon:logo];
    }
    [alert addButtonWithTitle:@"OK"];
    [alert runModal];
}

void showAlert(
    QWindow const *window,
    qint32 style,
    const QString &text,
    const QString &informativeText,
    const QStringList &buttons,
    const std::function<void(qint32 button)> &done
)
{
    NSAlert *const alert{[[NSAlert alloc] init]};
    [alert setAlertStyle:alertStyle(style)];
    [alert setMessageText:text.toNSString()];
    [alert setInformativeText:informativeText.toNSString()];
    // AppKit maps Return to the first button, Escape to "Cancel" and ⌘D to "Don't Save".
    std::ranges::for_each(buttons, [alert](const QString &title) { [alert addButtonWithTitle:title.toNSString()]; });

    NSWindow *const parent{nsWindow(window)};
    if (parent == nil) {
        done(buttonIndex([alert runModal]));
        return;
    }
    // The sheet answers after this returns. A block captures a C++ reference
    // as a reference, so it must capture a copy: a local, copied into the block.
    const std::function<void(qint32 button)> callback{done};
    [alert beginSheetModalForWindow:parent
                  completionHandler:^(NSModalResponse response) {
                    callback(buttonIndex(response));
                  }];
}

void showTextPrompt(
    QWindow const *window,
    const Prompt &prompt,
    Field field,
    const std::function<void(qint32 button, const QString &value)> &done
)
{
    NSAlert *const alert{[[NSAlert alloc] init]};
    [alert setAlertStyle:NSAlertStyleInformational];
    [alert setMessageText:prompt.text.toNSString()];
    [alert setInformativeText:prompt.informativeText.toNSString()];
    std::ranges::for_each(prompt.buttons, [alert](const QString &title) {
        [alert addButtonWithTitle:title.toNSString()];
    });

    // Its text, read when the alert ends.
    NSString * (^value)(){nil};
    // What takes the keys.
    NSView *focus{nil};
    if (field == Field::Lines) {
        constexpr CGFloat textWidth{460};
        constexpr CGFloat textHeight{180};
        NSScrollView *const scroll{[[NSScrollView alloc] initWithFrame:NSMakeRect(0, 0, textWidth, textHeight)]};
        [scroll setHasVerticalScroller:YES];
        [scroll setAutohidesScrollers:YES];
        [scroll setBorderType:NSBezelBorder];
        NSTextView *const text{[[NSTextView alloc] initWithFrame:[[scroll contentView] bounds]]};
        [text setAutoresizingMask:NSViewWidthSizable];
        [text setRichText:NO];
        [text setAllowsUndo:YES];
        [text setFont:[NSFont userFixedPitchFontOfSize:0]];
        [text setTextContainerInset:NSMakeSize(2, 4)];
        // Text as typed: no smart quotes, dashes or replacements.
        [text setAutomaticQuoteSubstitutionEnabled:NO];
        [text setAutomaticDashSubstitutionEnabled:NO];
        [text setAutomaticTextReplacementEnabled:NO];
        [text setContinuousSpellCheckingEnabled:YES];
        [text setString:prompt.value.toNSString()];
        [scroll setDocumentView:text];
        // Observing the text for the count until the alert ends (its value read).
        id observer{nil};
        const auto limit{static_cast<NSUInteger>(prompt.firstLineLimit)};
        [alert setAccessoryView:limit > 0 ? withFirstLineCount(scroll, text, limit, &observer) : scroll];
        // Return is the text's: the first button takes ⌘Return.
        if ([[alert buttons] count] > 0) {
            [[[alert buttons] firstObject] setKeyEquivalentModifierMask:NSEventModifierFlagCommand];
        }
        [alert layout];
        [[alert window] setInitialFirstResponder:text];
        focus = text;
        value = ^{
          if (observer != nil) {
              [[NSNotificationCenter defaultCenter] removeObserver:observer];
          }
          return [[text string] copy];
        };
    } else {
        constexpr CGFloat fieldWidth{260};
        constexpr CGFloat fieldHeight{24};
        NSTextField *const line{
            field == Field::Secure ? [[NSSecureTextField alloc] initWithFrame:NSMakeRect(0, 0, fieldWidth, fieldHeight)]
                                   : [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, fieldWidth, fieldHeight)]
        };
        [line setPlaceholderString:prompt.placeholderText.toNSString()];
        [line setStringValue:prompt.value.toNSString()];
        [alert setAccessoryView:line];
        [alert layout];
        [[alert window] setInitialFirstResponder:line];
        focus = line;
        value = ^{
          return [line stringValue];
        };
    }

    NSWindow *const parent{nsWindow(window)};
    if (parent == nil) {
        const qint32 button{buttonIndex([alert runModal])};
        done(button, QString::fromNSString(value()));
        return;
    }
    // A copy for the block, as in showAlert().
    const std::function<void(qint32 button, const QString &value)> callback{done};
    [alert beginSheetModalForWindow:parent
                  completionHandler:^(NSModalResponse response) {
                    callback(buttonIndex(response), QString::fromNSString(value()));
                  }];
    // Opened as another sheet or a menu ends, it may not become key: no caret, Return not its own.
    NSWindow *const sheet{[alert window]};
    dispatch_async(dispatch_get_main_queue(), ^{
      [sheet makeKeyWindow];
      [sheet makeFirstResponder:focus];
    });
}

} // namespace rask::nativedialogs
