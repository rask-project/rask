set(platform_sources Appearance.cpp ScreenLockInhibitor.cpp StatusBar.cpp)
set(platform_headers Appearance.h ScreenLockInhibitor.h StatusBar.h)
set(platform_libraries)
if(APPLE)
    list(APPEND platform_headers SystemColors.h)
    list(APPEND platform_sources SystemColors.cpp SystemColors_p.h MacSystemColors.mm)
    list(APPEND platform_libraries "-framework AppKit" "-framework IOKit" "-framework CoreFoundation")
else()
    list(APPEND platform_libraries Qt6::CorePrivate)
endif()

rask_add_qml_module(Platform
    URI Rask.Platform
    PUBLIC_HEADERS ${platform_headers}
    SOURCES ${platform_sources}
    PUBLIC_LIBRARIES
        Qt6::Gui
    LIBRARIES ${platform_libraries}
)
