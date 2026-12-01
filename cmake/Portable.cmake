set(MAGIXPLAYER_BASS_ARCHIVE "" CACHE FILEPATH "Optional local copy of the upstream x64 dependency archive")
set(MAGIXPLAYER_MFC_RUNTIME_DIR "" CACHE PATH "Optional directory containing the x64 MFC redistributable DLLs")

# The repository carries the import libraries and x86 add-ons. Use the x64
# dependencies from the matching upstream release, while building our own EXE
# and SciLexer DLL and installing skins and translations from this checkout.
set(upstream_url "https://github.com/zhongyang219/MusicPlayer2/releases/download/V2.78/MusicPlayer2_V2.78_x64.zip")
set(upstream_sha256 "195fa94c281f95b50658875f604e23852ed7559bae966fb9136df7f5226df839")
set(dependency_dir "${CMAKE_CURRENT_BINARY_DIR}/dependencies")
file(MAKE_DIRECTORY "${dependency_dir}")
if(MAGIXPLAYER_BASS_ARCHIVE)
    set(upstream_archive "${MAGIXPLAYER_BASS_ARCHIVE}")
else()
    set(upstream_archive "${dependency_dir}/bass-addons-x64.zip")
    file(DOWNLOAD "${upstream_url}" "${upstream_archive}"
        EXPECTED_HASH "SHA256=${upstream_sha256}" TLS_VERIFY ON TIMEOUT 120)
endif()
file(SHA256 "${upstream_archive}" archive_hash)
if(NOT archive_hash STREQUAL upstream_sha256)
    message(FATAL_ERROR "Unexpected SHA-256 for ${upstream_archive}")
endif()
set(assets_dir "${dependency_dir}/assets")
set(upstream_folder "MusicPlayer2_x64")
set(upstream_dir "${assets_dir}/${upstream_folder}")
if(NOT EXISTS "${assets_dir}/${upstream_sha256}.stamp")
    file(ARCHIVE_EXTRACT INPUT "${upstream_archive}" DESTINATION "${assets_dir}" PATTERNS
        "${upstream_folder}/bass*.dll" "${upstream_folder}/Encoder/*" "${upstream_folder}/Plugins/*"
        "${upstream_folder}/default_background.jpg" "${upstream_folder}/Logo/*"
        "${upstream_folder}/*.VisualElementsManifest.xml")
    file(TOUCH "${assets_dir}/${upstream_sha256}.stamp")
endif()

set(CMAKE_INSTALL_SYSTEM_RUNTIME_DESTINATION ".")
include(InstallRequiredSystemLibraries)
if(NOT CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS)
    message(FATAL_ERROR "Set MSVC_REDIST_DIR to the Visual C++ redistributable root.")
endif()
if(NOT MAGIXPLAYER_MFC_RUNTIME_DIR)
    file(GLOB msvc_redist_dirs LIST_DIRECTORIES TRUE "${MSVC_REDIST_DIR}/../*")
    find_path(mfc_runtime_dir NAMES mfc140u.dll PATHS ${msvc_redist_dirs}
        PATH_SUFFIXES x64/Microsoft.VC143.MFC NO_DEFAULT_PATH)
    set(MAGIXPLAYER_MFC_RUNTIME_DIR "${mfc_runtime_dir}")
endif()
if(NOT EXISTS "${MAGIXPLAYER_MFC_RUNTIME_DIR}/mfc140u.dll")
    message(FATAL_ERROR "Install the Visual Studio MFC redistributables or set MAGIXPLAYER_MFC_RUNTIME_DIR.")
endif()

file(CONFIGURE OUTPUT "${generated_dir}/global_cfg.ini"
    CONTENT "[config]\nportable_mode = true\n" NEWLINE_STYLE CRLF)
file(READ "${upstream_dir}/MusicPlayer2.VisualElementsManifest.xml" visual_elements)
string(REPLACE "MusicPlayer2" "MagixPlayer" visual_elements "${visual_elements}")
file(CONFIGURE OUTPUT "${generated_dir}/MagixPlayer.VisualElementsManifest.xml" CONTENT "${visual_elements}")

install(TARGETS MagixPlayer SciLexer RUNTIME DESTINATION "." CONFIGURATIONS Release)
install(FILES "${upstream_dir}/bass.dll" "${upstream_dir}/bass_fx.dll"
    "${CMAKE_CURRENT_SOURCE_DIR}/x64/Release/tag.dll" "${upstream_dir}/default_background.jpg"
    "${generated_dir}/global_cfg.ini" "${generated_dir}/MagixPlayer.VisualElementsManifest.xml"
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE" DESTINATION ".")
install(DIRECTORY "${upstream_dir}/Encoder" "${upstream_dir}/Plugins" DESTINATION ".")
install(DIRECTORY "${magix_dir}/language" "${magix_dir}/skins" DESTINATION ".")
install(DIRECTORY "${MAGIXPLAYER_MFC_RUNTIME_DIR}/" DESTINATION "." FILES_MATCHING PATTERN "*.dll")
install(FILES "${scintilla_dir}/License.txt" DESTINATION "." RENAME "Scintilla-License.txt")
foreach(size IN ITEMS 70x70 150x150)
    install(FILES "${upstream_dir}/Logo/MusicPlayer2.${size}Logo.png"
        DESTINATION Logo RENAME "MagixPlayer.${size}Logo.png")
endforeach()

set(CPACK_GENERATOR ZIP)
set(CPACK_PACKAGE_FILE_NAME "MagixPlayer_V${PROJECT_VERSION}_x64")
set(CPACK_PACKAGE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/packages")
include(CPack)
