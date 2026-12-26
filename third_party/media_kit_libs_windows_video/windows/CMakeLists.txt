# This file is a part of media_kit (https://github.com/media-kit/media-kit).
#
# Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
# All rights reserved.
# Use of this source code is governed by MIT license that can be found in the LICENSE file.

cmake_minimum_required(VERSION 3.14)

# This option is read by the other packages which are part of package:media_kit.
option(MEDIA_KIT_LIBS_AVAILABLE "package:media_kit libraries are available." ON)

set(PROJECT_NAME "media_kit_libs_windows_video")
project(${PROJECT_NAME} LANGUAGES CXX)

# Deal with MSVC incompatiblity
add_compile_definitions(_DISABLE_CONSTEXPR_MUTEX_CONSTRUCTOR)

# IngUn Media: its own build of libmpv, with every decoder and the sound filters
# (tool/engine makes it), lies in this folder. ANGLE is fetched and checked.
set(LIBMPV_SRC "${CMAKE_BINARY_DIR}/libmpv")
set(ANGLE_SRC "${CMAKE_BINARY_DIR}/ANGLE")

function(unpack archive sum to)
  file(SHA256 "${archive}" is)
  if(NOT is STREQUAL sum)
    message(FATAL_ERROR "${archive} is not the file expected")
  endif()
  if(NOT EXISTS "${to}/${sum}")
    file(REMOVE_RECURSE "${to}")
    file(MAKE_DIRECTORY "${to}")
    execute_process(COMMAND "${CMAKE_COMMAND}" -E tar xf "${archive}" WORKING_DIRECTORY "${to}" RESULT_VARIABLE failed)
    if(failed)
      message(FATAL_ERROR "${archive} could not be unpacked")
    endif()
    file(TOUCH "${to}/${sum}")
  endif()
endfunction()

unpack("${CMAKE_CURRENT_SOURCE_DIR}/libmpv.7z" "ffbbe0f9b79493a7e1e3bd27833df5d5a8b260cba6dab8c6be882b811a436549" "${LIBMPV_SRC}")
# media_kit_video looks for the headers without their folder.
file(GLOB MPV_HEADERS "${LIBMPV_SRC}/include/mpv/*.h")
file(COPY ${MPV_HEADERS} DESTINATION "${LIBMPV_SRC}/include")

set(ANGLE_SUM "cc5911bb15d596fd5a2b362613ad35b7093b427117269a7359054a65746a5f9a")
if(NOT EXISTS "${CMAKE_BINARY_DIR}/ANGLE.7z")
  file(DOWNLOAD "https://github.com/alexmercerind/flutter-windows-ANGLE-OpenGL-ES/releases/download/v1.0.1/ANGLE.7z"
    "${CMAKE_BINARY_DIR}/ANGLE.7z" EXPECTED_HASH "SHA256=${ANGLE_SUM}")
endif()
unpack("${CMAKE_BINARY_DIR}/ANGLE.7z" "${ANGLE_SUM}" "${ANGLE_SRC}")

set(PLUGIN_NAME "media_kit_libs_windows_video_plugin")

add_library(
  ${PLUGIN_NAME} SHARED
  "include/media_kit_libs_windows_video/media_kit_libs_windows_video_plugin_c_api.h"
  "media_kit_libs_windows_video_plugin_c_api.cpp"
)

apply_standard_settings(${PLUGIN_NAME})

set_target_properties(
  ${PLUGIN_NAME}
  PROPERTIES
  CXX_VISIBILITY_PRESET
  hidden
)
target_compile_definitions(
  ${PLUGIN_NAME}
  PRIVATE
  FLUTTER_PLUGIN_IMPL
)

target_include_directories(
  ${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include"
)
target_link_libraries(
  ${PLUGIN_NAME}
  PRIVATE
  flutter
  flutter_wrapper_plugin
)

set(
  media_kit_libs_windows_video_bundled_libraries
  "${LIBMPV_SRC}/libmpv-2.dll"
  "${ANGLE_SRC}/d3dcompiler_47.dll"
  "${ANGLE_SRC}/libEGL.dll"
  "${ANGLE_SRC}/libGLESv2.dll"
  "${ANGLE_SRC}/vk_swiftshader.dll"
  "${ANGLE_SRC}/vulkan-1.dll"
  "${ANGLE_SRC}/zlib.dll"
  PARENT_SCOPE
)
