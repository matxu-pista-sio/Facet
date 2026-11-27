qt_add_executable(facet-gallery main.cpp)

qt_add_qml_module(facet-gallery
    URI Facet.Gallery
    VERSION 1.0
    QML_FILES
        Main.qml
        GalleryContent.qml
        GalleryPage.qml
        Example.qml
        pages/ButtonsPage.qml
        pages/InputsPage.qml
        pages/SelectionPage.qml
        pages/OverlaysPage.qml
        pages/NavigationPage.qml
        pages/ComponentsPage.qml
        pages/GroupsPage.qml
        pages/DataPage.qml
        pages/IconsPage.qml
    SOURCES
        gallerytreemodel.h gallerytreemodel.cpp
)

target_link_libraries(facet-gallery PRIVATE
    Qt6::Gui Qt6::GuiPrivate Qt6::Quick Qt6::QuickControls2
    # Linking the backing library makes the style available without a plugin
    # search; with BUILD_SHARED_LIBS=OFF link Facet::BlueprintPlugin instead.
    Facet::Blueprint
)
