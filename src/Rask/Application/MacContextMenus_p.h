#pragma once

// The system's items in Qt's native context menus (MacContextMenus.mm): shown
// or not as each menu pops up, the popups watched from the first time they are
// turned off.
namespace rask::maccontextmenus
{

[[nodiscard]] bool systemItems() noexcept;
void setSystemItems(bool shown);

} // namespace rask::maccontextmenus
