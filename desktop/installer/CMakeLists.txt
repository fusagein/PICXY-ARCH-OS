# 🖤 PICXY Installer — minimal GUI around archinstall silent mode
cmake_minimum_required(VERSION 3.16)
project(picxy-installer LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick)

add_executable(picxy-installer
    main.cpp
    qml/qml.qrc
)

target_link_libraries(picxy-installer PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
)

install(TARGETS picxy-installer RUNTIME DESTINATION bin)
