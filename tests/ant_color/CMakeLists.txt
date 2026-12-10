# QML tests of the Facet.Ant ColorPicker (color math, text formats, panel
# editing) and of the Qt Quick Controls drawn late (DoubleSpinBox,
# DelayButton, GroupBox, Tumbler, SwipeDelegate), run headless with the
# Facet.Ant style.
qt_add_executable(tst_ant_color tst_ant_color.cpp)

target_compile_definitions(tst_ant_color PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_ant_color PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetAnt)

add_test(NAME ant_color COMMAND tst_ant_color)
set_tests_properties(ant_color PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
