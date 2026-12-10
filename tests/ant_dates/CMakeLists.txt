# QML tests of the Facet.Ant date and time pickers (date math, picking,
# panel modes, ranges, formats, time steps), run headless with the Facet.Ant
# style in a time zone with daylight saving time.
qt_add_executable(tst_ant_dates tst_ant_dates.cpp)

target_compile_definitions(tst_ant_dates PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    FACET_QML_IMPORT_PATH="${QT_QML_OUTPUT_DIRECTORY}")
target_link_libraries(tst_ant_dates PRIVATE
    Qt6::QuickTest Qt6::Qml Qt6::QuickControls2 FacetAnt)

add_test(NAME ant_dates COMMAND tst_ant_dates)
set_tests_properties(ant_dates PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;TZ=America/New_York")
