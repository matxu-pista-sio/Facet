find_package(Qt6 ${FACET_QT_MINIMUM_VERSION} REQUIRED COMPONENTS Test QuickTest)

# Every subdirectory with a CMakeLists.txt is one test (ant_tokens, ant_overlays, ...).
file(GLOB facet_test_dirs LIST_DIRECTORIES true CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*")
foreach(dir IN LISTS facet_test_dirs)
    if(IS_DIRECTORY "${dir}" AND EXISTS "${dir}/CMakeLists.txt")
        add_subdirectory("${dir}")
    endif()
endforeach()
