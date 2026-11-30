# Checks the C++ Ant Design token engine against antd's own output.
# The fixtures come from tools/gen_ant_tokens.mjs.
qt_add_executable(tst_ant_tokens tst_ant_tokens.cpp)

target_include_directories(tst_ant_tokens PRIVATE ${PROJECT_SOURCE_DIR}/src/Facet/Ant)
target_compile_definitions(tst_ant_tokens PRIVATE
    FACET_ANT_FIXTURES="${CMAKE_CURRENT_SOURCE_DIR}/fixtures")
target_link_libraries(tst_ant_tokens PRIVATE Qt6::Test Qt6::Gui Qt6::Qml FacetAnt)

add_test(NAME ant_tokens COMMAND tst_ant_tokens)
