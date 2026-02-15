cmake_minimum_required(VERSION 3.14)
project(webrtc_ruby C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

set(CMAKE_C_FLAGS_DEBUG "-g -O0")
set(CMAKE_C_FLAGS_RELEASE "-O3")

add_compile_definitions(WEBRTC_RUBY_BUILDING)

if(APPLE)
  set(CMAKE_C_VISIBILITY_PRESET hidden)
endif()

# Find libdatachannel
set(LIBDATACHANNEL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../vendor/libdatachannel")

if(EXISTS "${LIBDATACHANNEL_DIR}/build/libdatachannel.dylib" OR
   EXISTS "${LIBDATACHANNEL_DIR}/build/libdatachannel.so")
  message(STATUS "Found libdatachannel in vendor directory")
  set(DATACHANNEL_INCLUDE_DIR "${LIBDATACHANNEL_DIR}/include")
  set(DATACHANNEL_LIBRARY_DIR "${LIBDATACHANNEL_DIR}/build")

  if(APPLE)
    set(DATACHANNEL_LIBRARY "${DATACHANNEL_LIBRARY_DIR}/libdatachannel.dylib")
  else()
    set(DATACHANNEL_LIBRARY "${DATACHANNEL_LIBRARY_DIR}/libdatachannel.so")
  endif()
else()
  # Try pkg-config
  find_package(PkgConfig QUIET)
  if(PkgConfig_FOUND)
    pkg_check_modules(DATACHANNEL libdatachannel)
  endif()

  if(NOT DATACHANNEL_FOUND)
    message(FATAL_ERROR "libdatachannel not found. Build it first.")
  endif()
endif()

add_library(webrtc_ruby SHARED
  webrtc_ruby.c
)

target_include_directories(webrtc_ruby PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}
  ${DATACHANNEL_INCLUDE_DIR}
)

target_link_directories(webrtc_ruby PRIVATE
  ${DATACHANNEL_LIBRARY_DIR}
)

target_link_libraries(webrtc_ruby PRIVATE
  ${DATACHANNEL_LIBRARY}
)

if(APPLE)
  set_target_properties(webrtc_ruby PROPERTIES
    SUFFIX ".dylib"
    INSTALL_RPATH "@loader_path"
    BUILD_WITH_INSTALL_RPATH TRUE
  )
elseif(WIN32)
  set_target_properties(webrtc_ruby PROPERTIES
    SUFFIX ".dll"
  )
else()
  set_target_properties(webrtc_ruby PROPERTIES
    SUFFIX ".so"
    INSTALL_RPATH "$ORIGIN"
    BUILD_WITH_INSTALL_RPATH TRUE
  )
endif()

install(TARGETS webrtc_ruby
  LIBRARY DESTINATION lib
  RUNTIME DESTINATION bin
)
