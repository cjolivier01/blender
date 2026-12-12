# SPDX-FileCopyrightText: 2026 Blender Authors
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Build a small companion package that pins Blender to the version just packaged.
foreach(required_variable
    BLENDER_DEB_PACKAGE
    BLENDER_DEB_VERSION
    BLENDER_DEB_MAINTAINER
    BLENDER_DEB_OUTPUT_DIR
    BLENDER_DEB_STAGE_DIR)
  if(NOT DEFINED ${required_variable} OR "${${required_variable}}" STREQUAL "")
    message(FATAL_ERROR "${required_variable} is required")
  endif()
endforeach()

if(NOT BLENDER_DEB_PACKAGE MATCHES "^[a-z0-9][a-z0-9.+-]+$")
  message(FATAL_ERROR "Invalid Debian package name: ${BLENDER_DEB_PACKAGE}")
endif()
if(BLENDER_DEB_VERSION MATCHES "[/\r\n]")
  message(FATAL_ERROR "Invalid Debian package version: ${BLENDER_DEB_VERSION}")
endif()

find_program(DPKG_DEB_EXECUTABLE NAMES dpkg-deb REQUIRED)

set(pin_package "${BLENDER_DEB_PACKAGE}-pin")
set(control_directory "${BLENDER_DEB_STAGE_DIR}/DEBIAN")
set(preferences_directory "${BLENDER_DEB_STAGE_DIR}/etc/apt/preferences.d")
file(REMOVE_RECURSE "${control_directory}" "${BLENDER_DEB_STAGE_DIR}/etc")
file(MAKE_DIRECTORY "${control_directory}" "${preferences_directory}")
file(CHMOD
  "${BLENDER_DEB_STAGE_DIR}"
  "${control_directory}"
  "${BLENDER_DEB_STAGE_DIR}/etc"
  "${BLENDER_DEB_STAGE_DIR}/etc/apt"
  "${preferences_directory}"
  PERMISSIONS
    OWNER_READ OWNER_WRITE OWNER_EXECUTE
    GROUP_READ GROUP_EXECUTE
    WORLD_READ WORLD_EXECUTE)

set(control_file "${control_directory}/control")
file(WRITE "${control_file}"
"Package: ${pin_package}
Version: ${BLENDER_DEB_VERSION}
Section: graphics
Priority: optional
Architecture: all
Maintainer: ${BLENDER_DEB_MAINTAINER}
Depends: ${BLENDER_DEB_PACKAGE} (= ${BLENDER_DEB_VERSION})
Description: Keep Blender at the locally built version
 Installs an APT preference that pins Blender to version ${BLENDER_DEB_VERSION}.
")

set(preferences_file "${preferences_directory}/${pin_package}")
file(WRITE "${preferences_file}"
"# Remove the ${pin_package} package to allow other Blender versions.
Package: ${BLENDER_DEB_PACKAGE}
Pin: version ${BLENDER_DEB_VERSION}
Pin-Priority: 1001
")

file(CHMOD "${control_file}" "${preferences_file}"
  PERMISSIONS OWNER_READ OWNER_WRITE GROUP_READ WORLD_READ)

file(MAKE_DIRECTORY "${BLENDER_DEB_OUTPUT_DIR}")
set(output_file "${BLENDER_DEB_OUTPUT_DIR}/${pin_package}_${BLENDER_DEB_VERSION}_all.deb")
execute_process(
  COMMAND "${DPKG_DEB_EXECUTABLE}" --root-owner-group --build
    "${BLENDER_DEB_STAGE_DIR}" "${output_file}"
  RESULT_VARIABLE package_result
)
if(NOT package_result EQUAL 0)
  message(FATAL_ERROR "dpkg-deb failed with exit code ${package_result}")
endif()
message(STATUS "APT pin package: ${output_file}")
