# Facet.Ant: a Qt Quick Controls style that matches Ant Design (antd 6),
# plus the Ant Design components that Qt Quick Controls does not have.
#
# Tokens are computed at run time from a seed (primary color, border radius,
# light/dark/compact algorithms) by a C++ port of antd's theme derivation, so
# `Ant.primaryColor: "#00b96b"` re-themes everything below it.

# Style files: one per Qt Quick Controls type (QtQuick.Templates based, never
# importing QtQuick.Controls). Anything not listed falls back to Basic.
set(FACET_ANT_CONTROLS_BASE
    ApplicationWindow.qml
    Button.qml
    Frame.qml
    Label.qml
    Page.qml
    Pane.qml
    RoundButton.qml
    ToolButton.qml
)

set(FACET_ANT_CONTROLS_INPUTS
)

set(FACET_ANT_CONTROLS_SELECTION
)

set(FACET_ANT_CONTROLS_OVERLAYS
)

# Ant Design components that Qt Quick Controls does not have.
set(FACET_ANT_COMPONENTS
    Icon.qml
)

set(FACET_ANT_COMPONENTS_DISPLAY
)

set(FACET_ANT_COMPONENTS_FEEDBACK
)

# Building blocks shared by the controls; visible only inside this module.
set(FACET_ANT_INTERNAL
    ButtonColors.qml
    ButtonContent.qml
    DashedBorder.qml
    FocusOutline.qml
    Wave.qml
)

set(FACET_ANT_INTERNAL_MORE
)

set_source_files_properties(${FACET_ANT_INTERNAL} ${FACET_ANT_INTERNAL_MORE}
    PROPERTIES QT_QML_INTERNAL_TYPE TRUE)

# Singletons.
set(FACET_ANT_SINGLETONS
)
if(FACET_ANT_SINGLETONS)
    set_source_files_properties(${FACET_ANT_SINGLETONS} PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
endif()

qt_add_qml_module(FacetAnt
    URI Facet.Ant
    VERSION 1.0
    # Controls this style does not implement come from Basic (latest version).
    IMPORTS QtQuick.Controls.Basic
    DEPENDENCIES QtQuick QtQuick.Templates QtQuick.Controls.impl QtQuick.Shapes QtQuick.Effects
    SOURCES
        ant.h ant.cpp
        anttoken.h anttoken.cpp
        anticons.h anticons.cpp anticons_table.inc
        anttoken_properties.inc anttoken_assign.inc
        antthemeengine.h antthemeengine.cpp
        antcolors.h antcolors.cpp
    QML_FILES
        ${FACET_ANT_SINGLETONS}
        ${FACET_ANT_CONTROLS_BASE}
        ${FACET_ANT_CONTROLS_INPUTS}
        ${FACET_ANT_CONTROLS_SELECTION}
        ${FACET_ANT_CONTROLS_OVERLAYS}
        ${FACET_ANT_COMPONENTS}
        ${FACET_ANT_COMPONENTS_DISPLAY}
        ${FACET_ANT_COMPONENTS_FEEDBACK}
        ${FACET_ANT_INTERNAL}
        ${FACET_ANT_INTERNAL_MORE}
    RESOURCES
        fonts/facet-ant-icons.ttf
        fonts/facet-ant-icons-secondary.ttf
)
add_library(Facet::Ant ALIAS FacetAnt)
add_library(Facet::AntPlugin ALIAS FacetAntplugin)
set_target_properties(FacetAnt PROPERTIES EXPORT_NAME Ant)
set_target_properties(FacetAntplugin PROPERTIES EXPORT_NAME AntPlugin)

target_compile_features(FacetAnt PUBLIC cxx_std_17)
target_link_libraries(FacetAnt
    PRIVATE
        Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick
    PUBLIC
        Qt6::QuickControls2
)
target_compile_definitions(FacetAnt PRIVATE
    QT_NO_CAST_FROM_ASCII QT_NO_CAST_TO_ASCII)

# The token engine mirrors antd's JavaScript arithmetic step by step; fused
# multiply-adds would round differently at palette and alpha boundaries.
set_source_files_properties(antthemeengine.cpp PROPERTIES
    COMPILE_OPTIONS "$<$<CXX_COMPILER_ID:GNU,Clang,AppleClang>:-ffp-contract=off>")
