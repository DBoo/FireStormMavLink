cmake_minimum_required(VERSION 3.16)
project(firestormgcs VERSION 0.1 LANGUAGES CXX)

include(ExternalProject)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD 17)

set (CMAKE_C_FLAGS "-O3")
find_package(MAVSDK REQUIRED)
find_package(Qt6 REQUIRED COMPONENTS Quick Location )
find_package(Qt6 REQUIRED COMPONENTS Core)
find_package(Qt6 REQUIRED COMPONENTS Core)

set(Platform "Tablet" CACHE STRING "Choose platform at compile time")
set_property(CACHE Platform PROPERTY STRINGS "Tablet" "Phone")
message(INFO ": Platform set to  ${Platform} ")

if(Platform STREQUAL "Phone")
    set(DIMENSIONS_RESOURCE_FILE "qml/dimensions/1440x3120/dimensions.qrc")
elseif(Platform STREQUAL "Tablet")
    set(DIMENSIONS_RESOURCE_FILE "qml/dimensions/1200x1920/dimensions.qrc")
endif()

# Could not get mavlink to build nicely as a third party library
#add_custom_target(mavlink_dependency DEPENDS mavlink_external)


set(CMAKE_PREFIX_PATH ${EXTERNAL_INSTALL_PREFIX})


#add_subdirectory(extern/MAVSDK EXCLUDE_FROM_ALL)

qt_standard_project_setup(REQUIRES 6.8)



qt_add_executable(appfirestormgcs
    source/main.cpp
)

target_include_directories(appfirestormgcs PRIVATE
    /usr/local/include/mavsdk
)

qt_add_qml_module(appfirestormgcs
    URI firestormgcs
    VERSION 1.0
    QML_FILES
    RESOURCES ${DIMENSIONS_RESOURCE_FILE}
    RESOURCES qml.qrc
    RESOURCES qml/dark_icons.qrc
    RESOURCES qml/light_icons.qrc
    SOURCES source/imageprovider.h source/imageprovider.cpp
    SOURCES source/controller.h source/controller.cpp
    SOURCES source/mavlinkbridge.h source/mavlinkbridge.cpp
    SOURCES source/BatteryStatus.h
    SOURCES  source/vehiclePosition.h
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appfirestormgcs PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appfirestormgcs
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)



target_link_libraries(appfirestormgcs
    PRIVATE MAVSDK::mavsdk Qt6::Quick Qt6::Location Qt6::Positioning
)
target_link_libraries(appfirestormgcs PRIVATE Qt6::Core)
target_link_libraries(appfirestormgcs PRIVATE Qt6::Core)
#add_dependencies(appfirestormgcs firestormgcs)
include(GNUInstallDirs)
install(TARGETS appfirestormgcs
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
