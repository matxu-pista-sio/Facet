# QML tests of the Facet.Blueprint date and time components (date math,
# picking days and ranges, DateInput parsing, TimePicker stepping), run
# headless with the Facet.Blueprint style.
qt_add_executable(tst_blueprint_dates tst_blueprint_dates.cpp)

target_compile_definitions(tst_blueprint_dates PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_blueprint_dates PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetBlueprint)

add_test(NAME blueprint_dates COMMAND tst_blueprint_dates)
set_tests_properties(blueprint_dates PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
