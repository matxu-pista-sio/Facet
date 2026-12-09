# The Facet gallery: one app, one design system per run
# (`facet-gallery --design blueprint|ant`), plus headless screenshots.
qt_add_executable(facet-gallery main.cpp)

qt_add_qml_module(facet-gallery
    URI Facet.Gallery
    VERSION 1.0
    QML_FILES
        Main.qml

        blueprint/BlueprintGallery.qml
        blueprint/GalleryPage.qml
        blueprint/Example.qml
        blueprint/pages/ButtonsPage.qml
        blueprint/pages/InputsPage.qml
        blueprint/pages/SelectPage.qml
        blueprint/pages/DatesPage.qml
        blueprint/pages/SelectionPage.qml
        blueprint/pages/OverlaysPage.qml
        blueprint/pages/NavigationPage.qml
        blueprint/pages/ComponentsPage.qml
        blueprint/pages/GroupsPage.qml
        blueprint/pages/DataPage.qml
        blueprint/pages/IconsPage.qml

        ant/AntGallery.qml
        ant/AntGalleryPage.qml
        ant/AntExample.qml
        ant/pages/AntThemePage.qml
        ant/pages/AntButtonsPage.qml
        ant/pages/AntInputsPage.qml
        ant/pages/AntSelectPage.qml
        ant/pages/AntDatesPage.qml
        ant/pages/AntColorPage.qml
        ant/pages/AntSelectionPage.qml
        ant/pages/AntNavigationPage.qml
        ant/pages/AntOverlaysPage.qml
        ant/pages/AntDisplayPage.qml
        ant/pages/AntFeedbackPage.qml
        ant/pages/AntDataPage.qml
        ant/pages/AntIconsPage.qml
    SOURCES
        galleryapp.h galleryapp.cpp
        blueprint/gallerytreemodel.h blueprint/gallerytreemodel.cpp
        ant/antgallerytreemodel.h ant/antgallerytreemodel.cpp
)

target_link_libraries(facet-gallery PRIVATE
    Qt6::Gui Qt6::GuiPrivate Qt6::Quick Qt6::QuickControls2
    # Linking the backing libraries makes the styles available without a
    # plugin search; with BUILD_SHARED_LIBS=OFF link the *Plugin targets.
    Facet::Blueprint
    Facet::Ant
)

# The generated QML type registrations include headers by file name.
target_include_directories(facet-gallery PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/blueprint
    ${CMAKE_CURRENT_SOURCE_DIR}/ant)
