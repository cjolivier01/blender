# SPDX-FileCopyrightText: 2026 Blender Foundation
#
# SPDX-License-Identifier: GPL-2.0-or-later

# RPM packaging enables DESTDIR in packaging.cmake. Using that mode for DEB
# would preserve the build tree's local CMAKE_INSTALL_PREFIX in the package
# instead of using CPACK_PACKAGING_INSTALL_PREFIX.
if(CPACK_GENERATOR STREQUAL "DEB")
  set(CPACK_SET_DESTDIR OFF)
  set(CPACK_INSTALL_DEFAULT_DIRECTORY_PERMISSIONS
    OWNER_READ OWNER_WRITE OWNER_EXECUTE
    GROUP_READ GROUP_EXECUTE
    WORLD_READ WORLD_EXECUTE
  )

  # The application keeps its portable /opt layout. These links integrate it
  # with the command line, desktop launcher, and system icon theme.
  list(APPEND CPACK_INSTALLED_DIRECTORIES
    "@CMAKE_BINARY_DIR@/debian-integration"
    "/"
  )
endif()
