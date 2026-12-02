if(APPLE)
    set(window_effects MacWindowEffects.mm)
    set(window_libraries "-framework AppKit" "-framework QuartzCore")
else()
    set(window_effects NoWindowEffects.cpp)
    set(window_libraries)
endif()

rask_add_qml_module(Window
    URI Rask.Window
    PUBLIC_HEADERS
        NativeWindow.h
        GlassEffect.h
    SOURCES
        NativeWindow.cpp
        GlassEffect.cpp
        MacWindowEffects_p.h
        ${window_effects}
    QML_FILES
        GlassSurface.qml
    PUBLIC_LIBRARIES
        Qt6::Gui
        Qt6::Quick
    LIBRARIES ${window_libraries}
)
