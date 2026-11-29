#import <AppKit/AppKit.h>

#include "MacRecentDocuments_p.h"

#include <QGuiApplication>

#include <algorithm>
#include <ranges>

namespace rask::macrecent
{

namespace
{

// Tests run offscreen, outside an app bundle: leave the system's list alone.
bool available()
{
    return QGuiApplication::platformName() == QLatin1String("cocoa");
}

} // namespace

void replace(const QStringList &paths)
{
    if (!available()) {
        return;
    }
    NSDocumentController *const controller{[NSDocumentController sharedDocumentController]};
    [controller clearRecentDocuments:nil];
    // Each one noted goes to the top: the oldest first.
    std::ranges::for_each(paths | std::views::reverse, [controller](const QString &path) {
        [controller noteNewRecentDocumentURL:[NSURL fileURLWithPath:path.toNSString()]];
    });
}

void clear()
{
    if (!available()) {
        return;
    }
    [[NSDocumentController sharedDocumentController] clearRecentDocuments:nil];
}

} // namespace rask::macrecent
