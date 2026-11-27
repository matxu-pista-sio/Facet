# Facet.Blueprint: a Qt Quick Controls style that matches Palantir Blueprint,
# plus the Blueprint components that Qt Quick Controls does not have.

# Style files: one per Qt Quick Controls type. They derive from QtQuick.Templates
# and must not import QtQuick.Controls. Anything not listed falls back to Basic.
# The lists are split by area to keep them easy to scan.
set(FACET_BLUEPRINT_CONTROLS_BASE
    ApplicationWindow.qml
    Button.qml
    Frame.qml
    Label.qml
    Page.qml
    Pane.qml
    ToolButton.qml
)

set(FACET_BLUEPRINT_CONTROLS_INPUTS
    ComboBox.qml
    SpinBox.qml
    TextArea.qml
    TextField.qml
)
# T.SearchField is new in Qt 6.10.
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.10)
    list(APPEND FACET_BLUEPRINT_CONTROLS_INPUTS SearchField.qml)
endif()

set(FACET_BLUEPRINT_CONTROLS_SELECTION
    BusyIndicator.qml
    CheckBox.qml
    CheckDelegate.qml
    Dial.qml
    PageIndicator.qml
    ProgressBar.qml
    RadioButton.qml
    RadioDelegate.qml
    RangeSlider.qml
    Slider.qml
    Switch.qml
    SwitchDelegate.qml
)

set(FACET_BLUEPRINT_CONTROLS_OVERLAYS
    Dialog.qml
    DialogButtonBox.qml
    Drawer.qml
    ItemDelegate.qml
    Menu.qml
    MenuBar.qml
    MenuBarItem.qml
    MenuItem.qml
    MenuSeparator.qml
    Popup.qml
    ScrollBar.qml
    ScrollIndicator.qml
    ScrollView.qml
    SplitView.qml
    TabBar.qml
    TabButton.qml
    ToolBar.qml
    ToolSeparator.qml
    ToolTip.qml
)

# Blueprint-only components (Icon, Tag, Callout, Card, ...).
set(FACET_BLUEPRINT_COMPONENTS
    Icon.qml
    Spinner.qml
    ThemeTokens.qml
)

set(FACET_BLUEPRINT_COMPONENTS_EXTRAS
    InputGroup.qml
    Breadcrumbs.qml
    ButtonStrip.qml
    Callout.qml
    Card.qml
    Code.qml
    ControlGroup.qml
    Divider.qml
    EntityTitle.qml
    FormGroup.qml
    Heading.qml
    KeyCombo.qml
    Navbar.qml
    NavbarDivider.qml
    NavbarGroup.qml
    NavbarHeading.qml
    NonIdealState.qml
    Section.qml
    SectionCard.qml
    SegmentedControl.qml
    Skeleton.qml
    Tag.qml
)

set(FACET_BLUEPRINT_COMPONENTS_DATA
    Alert.qml
    Collapse.qml
    HorizontalHeaderView.qml
    HorizontalHeaderViewDelegate.qml
    HtmlTable.qml
    TableViewDelegate.qml
    Toast.qml
    Toaster.qml
    TreeViewDelegate.qml
    VerticalHeaderView.qml
    VerticalHeaderViewDelegate.qml
)

# Building blocks shared by the controls; visible only inside this module.
set(FACET_BLUEPRINT_INTERNAL
    ButtonBackground.qml
    ButtonContent.qml
    FocusRing.qml
    SurfaceBackground.qml
)

set(FACET_BLUEPRINT_INTERNAL_MORE
    InputBackground.qml
    InputStepper.qml
    SelectionDelegateBackground.qml
    SelectionIndicator.qml
    SelectionSliderHandle.qml
    SwitchIndicator.qml
    ComponentKey.qml
    ComponentSegment.qml
    DataCell.qml
    ToastButton.qml
    OverlayBackdrop.qml
)

set_source_files_properties(${FACET_BLUEPRINT_INTERNAL} ${FACET_BLUEPRINT_INTERNAL_MORE}
    PROPERTIES QT_QML_INTERNAL_TYPE TRUE)

# Singletons.
set(FACET_BLUEPRINT_SINGLETONS
    Colors.qml
    Tokens.qml
)
set_source_files_properties(${FACET_BLUEPRINT_SINGLETONS} PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(FacetBlueprint
    URI Facet.Blueprint
    VERSION 1.0
    # Controls this style does not implement come from Basic (latest version).
    IMPORTS QtQuick.Controls.Basic
    DEPENDENCIES QtQuick QtQuick.Templates QtQuick.Controls.impl QtQuick.Shapes QtQuick.Effects
    SOURCES
        blueprint.h blueprint.cpp
        blueprinticons.h blueprinticons.cpp
        blueprinticons_table.inc
    QML_FILES
        ${FACET_BLUEPRINT_SINGLETONS}
        ${FACET_BLUEPRINT_CONTROLS_BASE}
        ${FACET_BLUEPRINT_CONTROLS_INPUTS}
        ${FACET_BLUEPRINT_CONTROLS_SELECTION}
        ${FACET_BLUEPRINT_CONTROLS_OVERLAYS}
        ${FACET_BLUEPRINT_COMPONENTS}
        ${FACET_BLUEPRINT_COMPONENTS_EXTRAS}
        ${FACET_BLUEPRINT_COMPONENTS_DATA}
        ${FACET_BLUEPRINT_INTERNAL}
        ${FACET_BLUEPRINT_INTERNAL_MORE}
    RESOURCES
        fonts/blueprint-icons-16.ttf
        fonts/blueprint-icons-20.ttf
)
add_library(Facet::Blueprint ALIAS FacetBlueprint)
add_library(Facet::BlueprintPlugin ALIAS FacetBlueprintplugin)
# Installed/exported as Facet::Blueprint and Facet::BlueprintPlugin too.
set_target_properties(FacetBlueprint PROPERTIES EXPORT_NAME Blueprint)
set_target_properties(FacetBlueprintplugin PROPERTIES EXPORT_NAME BlueprintPlugin)

target_compile_features(FacetBlueprint PUBLIC cxx_std_17)
target_link_libraries(FacetBlueprint
    PRIVATE
        Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick
    PUBLIC
        Qt6::QuickControls2
)
target_compile_definitions(FacetBlueprint PRIVATE
    QT_NO_CAST_FROM_ASCII QT_NO_CAST_TO_ASCII)
