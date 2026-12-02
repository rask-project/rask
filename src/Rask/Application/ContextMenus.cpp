#include "ContextMenus.h"

#include "MacContextMenus_p.h"

namespace rask
{

ContextMenus::ContextMenus(QObject *parent) : QObject(parent) {}

bool ContextMenus::systemItems() noexcept
{
    return maccontextmenus::systemItems();
}

void ContextMenus::setSystemItems(bool shown)
{
    if (systemItems() == shown) {
        return;
    }
    maccontextmenus::setSystemItems(shown);
    emit systemItemsChanged();
}

} // namespace rask
