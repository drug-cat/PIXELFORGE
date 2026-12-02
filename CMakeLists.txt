cmake_minimum_required(VERSION 3.16)
project(PixelForge98 VERSION 2.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(SDL2 REQUIRED)
find_package(OpenGL REQUIRED)

add_executable(pixelforge98
    src/main.cpp
    src/pxf_format.hpp
    src/win98_theme.hpp
)

target_include_directories(pixelforge98 PRIVATE
    ${SDL2_INCLUDE_DIRS}
    src
)

target_link_libraries(pixelforge98 PRIVATE
    ${SDL2_LIBRARIES}
    OpenGL::GL
    dl
    pthread
)

install(TARGETS pixelforge98 DESTINATION bin)
