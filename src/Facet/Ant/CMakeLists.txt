# Facet.Ant: a Qt Quick Controls style that matches Ant Design (antd 6),
# plus the Ant Design components that Qt Quick Controls does not have.
#
# Tokens are computed at run time from a seed (primary color, border radius,
# light/dark/compact algorithms) by a C++ port of antd's theme derivation, so
# `Ant.primaryColor: "#00b96b"` re-themes everything below it.

# Files are grouped by area. Per area:
#   *_CONTROLS    style files, one per Qt Quick Controls type (QtQuick.Templates
#                 based, never importing QtQuick.Controls); anything not listed
#                 falls back to Basic
#   *_COMPONENTS  public Ant Design components Qt Quick Controls does not have
#   *_INTERNAL    building blocks, visible only inside this module

set(FACET_ANT_BASE_CONTROLS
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
set(FACET_ANT_BASE_COMPONENTS
    Icon.qml
)
set(FACET_ANT_BASE_INTERNAL
    BoxShadow.qml
    ButtonBackground.qml
    ButtonColors.qml
    ButtonContent.qml
    DashedBorder.qml
    FocusOutline.qml
    Wave.qml
)

# Inputs: TextField, TextArea, SpinBox, ComboBox, SearchField, Input, FormItem, SpaceCompact
set(FACET_ANT_INPUTS_CONTROLS
    ComboBox.qml
    SpinBox.qml
    TextArea.qml
    TextField.qml
    Tumbler.qml
)
# T.SearchField's placeholderText / selectTextByMouse are new in Qt 6.12.
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.12)
    list(APPEND FACET_ANT_INPUTS_CONTROLS SearchField.qml)
endif()
# T.DoubleSpinBox is new in Qt 6.11.
if(Qt6_VERSION VERSION_GREATER_EQUAL 6.11)
    list(APPEND FACET_ANT_INPUTS_CONTROLS DoubleSpinBox.qml)
endif()
set(FACET_ANT_INPUTS_COMPONENTS
    FormItem.qml
    Input.qml
    SpaceCompact.qml
)
set(FACET_ANT_INPUTS_INTERNAL
    InputBackground.qml
    InputContextMenu.qml
    InputColors.qml
    InputDropdown.qml
    InputNumberHandler.qml
    InputNumberStyle.qml
    InputNumberText.qml
    InputOption.qml
)

# Selection: CheckBox, RadioButton, Switch, Slider, ProgressBar, BusyIndicator, Rate, Segmented, ...
set(FACET_ANT_SELECTION_CONTROLS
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
set(FACET_ANT_SELECTION_COMPONENTS
    ProgressCircle.qml
    ProgressSteps.qml
    RadioGroup.qml
    Rate.qml
    Segmented.qml
    Spin.qml
)
set(FACET_ANT_SELECTION_INTERNAL
    SelectionCheckIndicator.qml
    SelectionDelegateBackground.qml
    SelectionDelegateLabel.qml
    SelectionLabel.qml
    SelectionRadioButtonItem.qml
    SelectionRadioIndicator.qml
    SelectionSliderHandle.qml
    SelectionSliderMarks.qml
    SelectionSpinDots.qml
    SelectionSwitchIndicator.qml
    SelectionValueTip.qml
    SelectionWave.qml
    slidermarks.js
)

# Overlays: Popup, ToolTip, Menu, Dialog, Drawer, Popconfirm
set(FACET_ANT_OVERLAYS_CONTROLS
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
set(FACET_ANT_OVERLAYS_COMPONENTS
    ModalConfirm.qml
    Popconfirm.qml
    Popover.qml
)
set(FACET_ANT_OVERLAYS_INTERNAL
    OverlayArrow.qml
    OverlayCloseButton.qml
    OverlaySurface.qml
)

# Navigation: TabBar, ToolBar, ScrollBar, ItemDelegate, NavMenu, Breadcrumb, Pagination, Steps
set(FACET_ANT_NAVIGATION_CONTROLS
    ItemDelegate.qml
    ScrollBar.qml
    ScrollIndicator.qml
    ScrollView.qml
    SplitView.qml
    TabBar.qml
    TabButton.qml
    ToolBar.qml
    ToolSeparator.qml
)
set(FACET_ANT_NAVIGATION_COMPONENTS
    Breadcrumb.qml
    NavMenu.qml
    Pagination.qml
    Steps.qml
)
set(FACET_ANT_NAVIGATION_INTERNAL
    NavMenuArrow.qml
    NavMenuController.qml
    NavMenuItemRow.qml
    NavMenuPopup.qml
    NavMenuPopupHost.qml
    NavPagerItem.qml
    NavRowContent.qml
    NavStepItem.qml
    NavTabAddButton.qml
)

# Display: Typography, Divider, Tag, Badge, Avatar, Card, Statistic, Empty, Result
set(FACET_ANT_DISPLAY_CONTROLS
    GroupBox.qml
    SwipeDelegate.qml
)
set(FACET_ANT_DISPLAY_COMPONENTS
    Avatar.qml
    AvatarGroup.qml
    Badge.qml
    BadgeRibbon.qml
    Card.qml
    CardMeta.qml
    CheckableTag.qml
    Divider.qml
    Empty.qml
    Link.qml
    Paragraph.qml
    Result.qml
    Statistic.qml
    Tag.qml
    Title.qml
    Typography.qml
)
set(FACET_ANT_DISPLAY_INTERNAL
    DisplayColors.qml
    DisplayEmptyImage.qml
    DisplayEmptySimpleImage.qml
)

# Data: Tree / Table delegates, Table, Descriptions, Timeline, Collapse, List, Skeleton
set(FACET_ANT_DATA_CONTROLS
    HorizontalHeaderView.qml
    HorizontalHeaderViewDelegate.qml
    SelectionRectangle.qml
    TableViewDelegate.qml
    TreeViewDelegate.qml
    VerticalHeaderView.qml
    VerticalHeaderViewDelegate.qml
)
set(FACET_ANT_DATA_COMPONENTS
    Collapse.qml
    CollapsePanel.qml
    Descriptions.qml
    DescriptionsItem.qml
    List.qml
    ListItem.qml
    ListItemMeta.qml
    Skeleton.qml
    SkeletonAvatar.qml
    SkeletonButton.qml
    SkeletonInput.qml
    Table.qml
    Timeline.qml
)
set(FACET_ANT_DATA_INTERNAL
    DataCell.qml
    DataDescriptionsCell.qml
    DataEmpty.qml
    DataFilterDropdown.qml
    DataHeaderCell.qml
    DataSkeletonBlock.qml
    DataSorter.qml
)

# Feedback: Alert, messages, notifications, FloatButton, Layout
set(FACET_ANT_FEEDBACK_CONTROLS
)
set(FACET_ANT_FEEDBACK_COMPONENTS
    Alert.qml
    BackTop.qml
    FloatButton.qml
    FloatButtonGroup.qml
    LayoutContent.qml
    LayoutFooter.qml
    LayoutHeader.qml
    LayoutSider.qml
    MessageHost.qml
    NotificationHost.qml
)
set(FACET_ANT_FEEDBACK_INTERNAL
    FeedbackNotice.qml
    FeedbackNoticeList.qml
)

# Dates: calendar controls (MonthGrid, ...), DatePicker, RangePicker, TimePicker, Calendar
set(FACET_ANT_DATES_CONTROLS
    DayOfWeekRow.qml
    MonthGrid.qml
    WeekNumberColumn.qml
)
set(FACET_ANT_DATES_COMPONENTS
    CalendarView.qml
    DatePicker.qml
    RangePicker.qml
    TimePicker.qml
)
set(FACET_ANT_DATES_INTERNAL
    DateCell.qml
    DateMath.qml
    DatePanel.qml
    PickerChevron.qml
    PickerDropdown.qml
    PickerFooter.qml
    PickerHeader.qml
    PickerPresets.qml
    PickerSuffix.qml
    PickerTimeColumn.qml
    PickerTimePanel.qml
)

# Select: Select (multiple / tags / search / clear), AutoComplete, Cascader
set(FACET_ANT_SELECT_CONTROLS
)
set(FACET_ANT_SELECT_COMPONENTS
    AutoComplete.qml
    Cascader.qml
    Select.qml
)
set(FACET_ANT_SELECT_INTERNAL
    CascaderColumn.qml
    selectoptions.js
    SelectOption.qml
    SelectPopup.qml
    SelectSuffix.qml
    SelectTag.qml
)

# Color: ColorPicker
set(FACET_ANT_COLOR_CONTROLS
)
set(FACET_ANT_COLOR_COMPONENTS
    ColorPicker.qml
)
set(FACET_ANT_COLOR_INTERNAL
    ColorChecker.qml
    ColorFormatSelect.qml
    ColorHandle.qml
    ColorModel.qml
    ColorPalette.qml
    ColorPanel.qml
    ColorPresets.qml
    ColorSlider.qml
    ColorStepper.qml
    ColorSwatch.qml
)

set(FACET_ANT_AREAS BASE INPUTS SELECTION OVERLAYS NAVIGATION DISPLAY DATA FEEDBACK DATES SELECT COLOR)
set(FACET_ANT_QML_FILES)
foreach(area IN LISTS FACET_ANT_AREAS)
    list(APPEND FACET_ANT_QML_FILES
        ${FACET_ANT_${area}_CONTROLS} ${FACET_ANT_${area}_COMPONENTS} ${FACET_ANT_${area}_INTERNAL})
    if(FACET_ANT_${area}_INTERNAL)
        set_source_files_properties(${FACET_ANT_${area}_INTERNAL} PROPERTIES QT_QML_INTERNAL_TYPE TRUE)
    endif()
endforeach()

# Singletons (the C++ ones register themselves).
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
        ${FACET_ANT_QML_FILES}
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
