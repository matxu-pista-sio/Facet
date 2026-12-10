# QML tests of the Facet.Blueprint core components (EditableText, PanelStack,
# CardList and the control cards, CompoundTag, HotkeysDialog,
# MultistepDialog, FileInput, DoubleSpinBox), run headless with the
# Facet.Blueprint style.
qt_add_executable(tst_blueprint_core tst_blueprint_core.cpp)

target_compile_definitions(tst_blueprint_core PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_blueprint_core PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetBlueprint)

add_test(NAME blueprint_core COMMAND tst_blueprint_core)
set_tests_properties(blueprint_core PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
