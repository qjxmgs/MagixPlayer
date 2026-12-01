cmake_minimum_required(VERSION 3.24)
project(MagixPlayer VERSION 2.78 LANGUAGES CXX RC)

if(NOT WIN32 OR NOT CMAKE_CXX_COMPILER_ID STREQUAL "MSVC" OR NOT CMAKE_SIZEOF_VOID_P EQUAL 8)
    message(FATAL_ERROR "Use the x64 MSVC tools for MagixPlayer's CMake build.")
endif()

set(magix_dir "${CMAKE_CURRENT_SOURCE_DIR}/MagixPlayer")
set(scintilla_dir "${CMAKE_CURRENT_SOURCE_DIR}/scintilla")
set(MAGIXPLAYER_MFC_ROOT "" CACHE PATH "Optional ATL/MFC root containing include and lib/x64")

# Share the source lists with the checked-in Visual Studio solution.
function(read_project_sources out_var project_file)
    get_filename_component(project_dir "${project_file}" DIRECTORY)
    file(STRINGS "${project_file}" entries REGEX "<ClCompile Include=")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${project_file}")
    set(sources)
    foreach(entry IN LISTS entries)
        string(REGEX REPLACE ".*<ClCompile Include=\"([^\"]+)\".*" "\\1" source "${entry}")
        string(REPLACE "\\" "/" source "${source}")
        list(APPEND sources "${project_dir}/${source}")
    endforeach()
    set(${out_var} "${sources}" PARENT_SCOPE)
endfunction()

read_project_sources(scintilla_sources "${scintilla_dir}/win32/SciLexer.vcxproj")
add_library(SciLexer SHARED ${scintilla_sources} "${scintilla_dir}/win32/ScintRes.rc")
target_compile_features(SciLexer PRIVATE cxx_std_17)
target_compile_definitions(SciLexer PRIVATE WIN32 UNICODE _UNICODE SCI_LEXER _CRT_SECURE_NO_DEPRECATE
    _SCL_SECURE_NO_WARNINGS _WINDOWS _USRDLL)
target_include_directories(SciLexer PRIVATE "${scintilla_dir}/include"
    "${scintilla_dir}/src" "${scintilla_dir}/lexlib")
target_link_libraries(SciLexer PRIVATE gdi32 imm32 ole32 oleaut32 msimg32)

find_package(Git QUIET)
if(Git_FOUND)
    execute_process(COMMAND "${GIT_EXECUTABLE}" rev-parse HEAD
        WORKING_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}"
        OUTPUT_VARIABLE commit_hash OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
endif()
string(TIMESTAMP compile_time "%Y-%m-%d %H:%M:%S")
set(generated_dir "${CMAKE_CURRENT_BINARY_DIR}/generated")
file(CONFIGURE OUTPUT "${generated_dir}/compile_time.txt"
    CONTENT "${compile_time}\n${commit_hash}\n" NEWLINE_STYLE CRLF)

read_project_sources(magix_sources "${magix_dir}/MagixPlayer.vcxproj")
add_executable(MagixPlayer WIN32 ${magix_sources} "${magix_dir}/MagixPlayer.rc")
add_dependencies(MagixPlayer SciLexer)
target_compile_definitions(MagixPlayer PRIVATE UNICODE _UNICODE _WINDOWS _AFXDLL)
target_compile_options(MagixPlayer PRIVATE $<$<COMPILE_LANGUAGE:CXX>:/std:c++latest /W3 /sdl>)
target_precompile_headers(MagixPlayer PRIVATE "$<$<COMPILE_LANGUAGE:CXX>:${magix_dir}/stdafx.h>")
set_source_files_properties("${magix_dir}/tinyxml2/tinyxml2.cpp" PROPERTIES SKIP_PRECOMPILE_HEADERS ON)
set_source_files_properties("${magix_dir}/MagixPlayer.rc" PROPERTIES
    OBJECT_DEPENDS "${generated_dir}/compile_time.txt")
target_include_directories(MagixPlayer PRIVATE "${magix_dir}" "${generated_dir}")
target_link_directories(MagixPlayer PRIVATE "${magix_dir}")
if(MAGIXPLAYER_MFC_ROOT)
    target_include_directories(MagixPlayer PRIVATE "${MAGIXPLAYER_MFC_ROOT}/include")
    target_link_directories(MagixPlayer PRIVATE "${MAGIXPLAYER_MFC_ROOT}/lib/x64")
endif()
target_link_libraries(MagixPlayer PRIVATE "${magix_dir}/bass_x64.lib" PowrProf delayimp)
target_link_options(MagixPlayer PRIVATE
    /ENTRY:wWinMainCRTStartup
    /DELAYLOAD:api-ms-win-core-winrt-l1-1-0.dll
    /DELAYLOAD:api-ms-win-core-winrt-string-l1-1-0.dll
    /DELAYLOAD:api-ms-win-shcore-stream-winrt-l1-1-0.dll
    /DELAYLOAD:powrprof.dll)

option(MAGIXPLAYER_PACKAGE "Enable portable ZIP packaging" OFF)
if(MAGIXPLAYER_PACKAGE)
    include(cmake/Portable.cmake)
endif()
