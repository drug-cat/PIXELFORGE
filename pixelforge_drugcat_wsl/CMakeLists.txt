cmake_minimum_required(VERSION 3.16)
project(PixelForge_DRUG_CAT VERSION 3.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(SDL2 REQUIRED)

add_executable(pixelforge
    src/main.cpp
    src/pxf_format.hpp
    src/classic_theme.hpp
)

target_include_directories(pixelforge PRIVATE
    ${SDL2_INCLUDE_DIRS}
    src
)

target_link_libraries(pixelforge PRIVATE
    ${SDL2_LIBRARIES}
    dl
    pthread
)

install(TARGETS pixelforge DESTINATION bin)

