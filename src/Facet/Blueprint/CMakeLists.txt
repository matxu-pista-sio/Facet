# Facet.Blueprint: a Qt Quick Controls style that matches Palantir Blueprint,
# plus the Blueprint components that Qt Quick Controls does not have.

# Files are grouped by area. Per area:
#   *_CONTROLS    style files, one per Qt Quick Controls type (QtQuick.Templates
#                 based, never importing QtQuick.Controls); anything not listed
#                 falls back to Basic
#   *_COMPONENTS  public Blueprint components Qt Quick Controls does not have
#   *_INTERNAL    building blocks, visible only inside this module

# Base: buttons, surfaces, text, icons
set(FACET_BLUEPRINT_BASE_CONTROLS
    ApplicationWindow.qml
    Button.qml
    DelayButton.qml
    Frame.qml
    Label.qml
    Page.qml
    Pane.qml
    RoundButton.qml
    ToolButton.qml
)
set(FACET_BLUEPRINT_BASE_COMPONENTS
    Icon.qml
    Spinner.qml
    ThemeTokens.qml
)
set(FACET_BLUEPRINT_BASE_INTERNAL
    ButtonBackground.qml
    ButtonContent.qml
    FocusRing.qml
    SurfaceBackground.qml
)

# Inputs: TextField, TextArea, SpinBox, ComboBox, SearchField, InputGroup, FormGroup, ...
set(FACET_BLUEPRINT_INPUTS_CONTROLS
    ComboBox.qml
    SpinBox.qml
    TextArea.qml
    TextField.qml
)
# T.SearchField is new in Qt 6.10, T.DoubleSpinBox in Qt 6.11.
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.10)
    list(APPEND FACET_BLUEPRINT_INPUTS_CONTROLS SearchField.qml)
endif()
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.11)
    list(APPEND FACET_BLUEPRINT_INPUTS_CONTROLS DoubleSpinBox.qml)
endif()
set(FACET_BLUEPRINT_INPUTS_COMPONENTS
    ControlGroup.qml
    EditableText.qml
    FileInput.qml
    FormGroup.qml
    InputGroup.qml
    SegmentedControl.qml
)
set(FACET_BLUEPRINT_INPUTS_INTERNAL
    InputBackground.qml
    InputStepper.qml
    NumericInputBackground.qml
    NumericInputText.qml
)

# Selection: CheckBox, RadioButton, Switch, Slider, ProgressBar, BusyIndicator, ...
set(FACET_BLUEPRINT_SELECTION_CONTROLS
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
    Tumbler.qml
)
set(FACET_BLUEPRINT_SELECTION_COMPONENTS
)
set(FACET_BLUEPRINT_SELECTION_INTERNAL
    SelectionDelegateBackground.qml
    SelectionIndicator.qml
    SelectionSliderHandle.qml
    SwitchIndicator.qml
)

# Overlays: Popup, ToolTip, Menu, Dialog, Drawer, Alert, Toast
set(FACET_BLUEPRINT_OVERLAYS_CONTROLS
    Dialog.qml
    DialogButtonBox.qml
    Drawer.qml
    Menu.qml
    MenuBar.qml
    MenuBarItem.qml
    MenuItem.qml
    MenuSeparator.qml
    Popup.qml
    ToolTip.qml
)
set(FACET_BLUEPRINT_OVERLAYS_COMPONENTS
    Alert.qml
    DialogStep.qml
    HotkeysDialog.qml
    MultistepDialog.qml
    Toast.qml
    Toaster.qml
)
set(FACET_BLUEPRINT_OVERLAYS_INTERNAL
    OverlayBackdrop.qml
    ToastButton.qml
)

# Navigation: TabBar, ToolBar, ScrollBar, ItemDelegate, Navbar, Breadcrumbs
set(FACET_BLUEPRINT_NAVIGATION_CONTROLS
    ItemDelegate.qml
    ScrollBar.qml
    ScrollIndicator.qml
    ScrollView.qml
    SplitView.qml
    StackView.qml
    SwipeDelegate.qml
    TabBar.qml
    TabButton.qml
    ToolBar.qml
    ToolSeparator.qml
)
set(FACET_BLUEPRINT_NAVIGATION_COMPONENTS
    Breadcrumbs.qml
    Navbar.qml
    NavbarDivider.qml
    NavbarGroup.qml
    NavbarHeading.qml
    PanelStack.qml
)
set(FACET_BLUEPRINT_NAVIGATION_INTERNAL
    PanelStackView.qml
)

# Display: Tag, Callout, Card, Section, NonIdealState, EntityTitle, ...
set(FACET_BLUEPRINT_DISPLAY_CONTROLS
    GroupBox.qml
)
set(FACET_BLUEPRINT_DISPLAY_COMPONENTS
    ButtonStrip.qml
    Callout.qml
    Card.qml
    CardList.qml
    CheckboxCard.qml
    Code.qml
    Collapse.qml
    CompoundTag.qml
    Divider.qml
    EntityTitle.qml
    Heading.qml
    KeyCombo.qml
    NonIdealState.qml
    RadioCard.qml
    Section.qml
    SectionCard.qml
    Skeleton.qml
    SwitchCard.qml
    Tag.qml
)
set(FACET_BLUEPRINT_DISPLAY_INTERNAL
    CardBackground.qml
    ComponentKey.qml
    ComponentSegment.qml
)

# Data: tree and table delegates, header views, HtmlTable
set(FACET_BLUEPRINT_DATA_CONTROLS
    HorizontalHeaderView.qml
    HorizontalHeaderViewDelegate.qml
    SelectionRectangle.qml
    TableViewDelegate.qml
    TreeViewDelegate.qml
    VerticalHeaderView.qml
    VerticalHeaderViewDelegate.qml
)
set(FACET_BLUEPRINT_DATA_COMPONENTS
    HtmlTable.qml
)
set(FACET_BLUEPRINT_DATA_INTERNAL
    DataCell.qml
)

# Dates (@blueprintjs/datetime): calendar controls, DatePicker, DateInput, TimePicker, ...
set(FACET_BLUEPRINT_DATES_CONTROLS
    DayOfWeekRow.qml
    MonthGrid.qml
    WeekNumberColumn.qml
)
set(FACET_BLUEPRINT_DATES_COMPONENTS
    DateInput.qml
    DatePicker.qml
    DateRangeInput.qml
    DateRangePicker.qml
    TimePicker.qml
)
set(FACET_BLUEPRINT_DATES_INTERNAL
    DateDay.qml
    DateMonthView.qml
    DatePopover.qml
    DateShortcuts.qml
    DateUtils.js
)
# A JS library the date components import by file name; no qmldir entry.
set_source_files_properties(DateUtils.js PROPERTIES QT_QML_SKIP_QMLDIR_ENTRY TRUE)

# Select (@blueprintjs/select): Select, Suggest, MultiSelect, Omnibar, and TagInput
set(FACET_BLUEPRINT_SELECT_CONTROLS
)
set(FACET_BLUEPRINT_SELECT_COMPONENTS
    MultiSelect.qml
    Omnibar.qml
    Select.qml
    Suggest.qml
    TagInput.qml
)
set(FACET_BLUEPRINT_SELECT_INTERNAL
    SelectMenu.qml
    SelectMenuItem.qml
    SelectPopup.qml
    SelectQueryList.qml
)

set(FACET_BLUEPRINT_AREAS BASE INPUTS SELECTION OVERLAYS NAVIGATION DISPLAY DATA DATES SELECT)
set(FACET_BLUEPRINT_QML_FILES)
foreach(area IN LISTS FACET_BLUEPRINT_AREAS)
    list(APPEND FACET_BLUEPRINT_QML_FILES
        ${FACET_BLUEPRINT_${area}_CONTROLS}
        ${FACET_BLUEPRINT_${area}_COMPONENTS}
        ${FACET_BLUEPRINT_${area}_INTERNAL})
    if(FACET_BLUEPRINT_${area}_INTERNAL)
        set_source_files_properties(${FACET_BLUEPRINT_${area}_INTERNAL}
            PROPERTIES QT_QML_INTERNAL_TYPE TRUE)
    endif()
endforeach()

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
    # QtQuick.Dialogs: FileInput opens the platform's FileDialog.
    DEPENDENCIES QtQuick QtQuick.Templates QtQuick.Controls.impl QtQuick.Shapes QtQuick.Effects QtQuick.Dialogs
    SOURCES
        blueprint.h blueprint.cpp
        blueprinticons.h blueprinticons.cpp
        blueprinticons_table.inc
    QML_FILES
        ${FACET_BLUEPRINT_SINGLETONS}
        ${FACET_BLUEPRINT_QML_FILES}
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
