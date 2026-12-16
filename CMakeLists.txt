cmake_minimum_required(VERSION 3.16)
project(sis VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(PkgConfig REQUIRED)
pkg_check_modules(PQXX REQUIRED IMPORTED_TARGET libpqxx)

# Core library: everything except main(). Tests link against it too.
add_library(sis_core
    src/validation.cpp
    src/logger.cpp
    src/database.cpp
)
target_include_directories(sis_core PUBLIC include)
target_link_libraries(sis_core PUBLIC PkgConfig::PQXX)
target_compile_options(sis_core PRIVATE -Wall -Wextra -Wpedantic)

add_executable(sis src/main.cpp)
target_link_libraries(sis PRIVATE sis_core)
target_compile_options(sis PRIVATE -Wall -Wextra -Wpedantic)

# Tests: cmake -DSIS_BUILD_TESTS=ON ...   (needs libgtest-dev)
option(SIS_BUILD_TESTS "Build unit and integration tests" OFF)
if(SIS_BUILD_TESTS)
    enable_testing()
    find_package(GTest REQUIRED)
    include(GoogleTest)

    add_executable(sis_tests
        tests/test_validation.cpp
        tests/test_database.cpp
    )
    target_link_libraries(sis_tests PRIVATE sis_core GTest::gtest_main)
    target_compile_options(sis_tests PRIVATE -Wall -Wextra -Wpedantic)
    gtest_discover_tests(sis_tests)
endif()
