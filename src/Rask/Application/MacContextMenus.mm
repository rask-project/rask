#import <AppKit/AppKit.h>

#include "MacContextMenus_p.h"

#include <objc/runtime.h>

namespace
{

bool &wanted() noexcept
{
    static bool systemItems{true};
    return systemItems;
}

// Qt's NSMenu subclass: other menus (the system's) keep their items.
Class qtMenuClass()
{
    static Class const menuClass{NSClassFromString(@"QCocoaNSMenu")};
    return menuClass;
}

void prepare(NSMenu *menu)
{
    if ([menu isKindOfClass:qtMenuClass()]) {
        menu.allowsContextMenuPlugIns = wanted() ? YES : NO;
    }
}

// The flag is read as the menu pops up: AppKit reads its own field, not the
// getter, and Qt's initializers cannot be replaced safely under ARC.
void watchPositionedPopUps()
{
    objc_method *const method
    {
        class_getInstanceMethod([NSMenu class], @selector(popUpMenuPositioningItem:atLocation:inView:))
    };
    using PopUp = BOOL (*)(id, SEL, NSMenuItem *, NSPoint, NSView *);
    auto const original{reinterpret_cast<PopUp>(method_getImplementation(method))};
    method_setImplementation(
        method,
        imp_implementationWithBlock(^BOOL(NSMenu *menu, NSMenuItem *item, NSPoint location, NSView *view) {
          prepare(menu);
          return original(menu, @selector(popUpMenuPositioningItem:atLocation:inView:), item, location, view);
        })
    );
}

void watchContextPopUps()
{
    objc_method *const method
    {
        class_getClassMethod([NSMenu class], @selector(popUpContextMenu:withEvent:forView:))
    };
    using PopUp = void (*)(id, SEL, NSMenu *, NSEvent *, NSView *);
    auto const original{reinterpret_cast<PopUp>(method_getImplementation(method))};
    method_setImplementation(
        method,
        imp_implementationWithBlock(^(id menuClass, NSMenu *menu, NSEvent *event, NSView *view) {
          prepare(menu);
          original(menuClass, @selector(popUpContextMenu:withEvent:forView:), menu, event, view);
        })
    );
}

} // namespace

namespace rask::maccontextmenus
{

bool systemItems() noexcept
{
    return wanted();
}

void setSystemItems(bool shown)
{
    wanted() = shown;
    static bool watching{false};
    if (shown || watching || qtMenuClass() == nil) {
        return;
    }
    watching = true;
    watchPositionedPopUps();
    watchContextPopUps();
}

} // namespace rask::maccontextmenus
