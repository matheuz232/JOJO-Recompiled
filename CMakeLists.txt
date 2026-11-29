cmake_minimum_required(VERSION 3.20)
project(JOJORecompiled VERSION 0.2.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
if(MSVC)
  add_compile_options(/W4 /utf-8)
  add_compile_options($<$<COMPILE_LANGUAGE:CXX>:/permissive->)
else()
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()
enable_testing()

add_library(jojo_core STATIC
  src/core/version.cpp
  src/core/settings.cpp
  src/core/presentation.cpp
  src/core/input.cpp
  src/core/settings_menu.cpp
  src/core/training.cpp
  src/core/rollback.cpp
  src/core/network_protocol.cpp
  src/core/online_session.cpp
  src/core/disc_image.cpp
  src/core/disc_media.cpp
  src/core/iso9660.cpp
  src/core/ps1_system_cnf.cpp
  src/core/ps1_exe.cpp
  src/core/ps1_installation.cpp
  src/core/ps1_memory_bus.cpp
  src/core/ps1_executable_loader.cpp
  src/core/ps1_hle_bios.cpp
  src/core/ps1_boot_runtime.cpp
  src/core/ps1_boot_report_io.cpp
  src/core/ps1_max3_explorer.cpp
  src/core/ps1_max3_report_io.cpp
  src/core/mips_decoder.cpp
  src/core/r3000a_reference_executor.cpp
  src/core/revision.cpp
  src/core/conversion.cpp
  src/core/runtime.cpp
  src/core/device_id.cpp
  src/core/semver.cpp
  src/core/sha256.cpp
  src/core/mod_runtime.cpp
  src/core/mod_resolver.cpp
  src/core/mod_content.cpp
  src/core/mod_policy.cpp
  src/core/native_mod_loader.cpp
)
target_include_directories(jojo_core PUBLIC src)
if(CMAKE_DL_LIBS)
  target_link_libraries(jojo_core PUBLIC ${CMAKE_DL_LIBS})
endif()

if(WIN32)
  add_library(jojo_win32_input_host STATIC src/platform/windows/controller_win32.cpp)
  target_compile_definitions(jojo_win32_input_host PRIVATE UNICODE _UNICODE _WIN32_WINNT=0x0A00 WINVER=0x0A00)
  target_link_libraries(jojo_win32_input_host PUBLIC jojo_core setupapi hid user32)

  add_executable(jojo_recompiled WIN32 src/app_win32/main.cpp src/app_win32/presentation_host.cpp)
  set_target_properties(jojo_recompiled PROPERTIES OUTPUT_NAME "JOJO-Recompiled")
  target_compile_definitions(jojo_recompiled PRIVATE UNICODE _UNICODE _WIN32_WINNT=0x0A00 WINVER=0x0A00)
  target_link_libraries(jojo_recompiled PRIVATE jojo_core jojo_win32_input_host shell32 ole32 uuid d3d11 dxgi)

  add_executable(jojo_win32_image_selection_tests tests/test_win32_image_selection.cpp src/app_win32/main.cpp)
  target_compile_definitions(jojo_win32_image_selection_tests PRIVATE UNICODE _UNICODE _WIN32_WINNT=0x0A00 WINVER=0x0A00)
  target_link_libraries(jojo_win32_image_selection_tests PRIVATE jojo_core shell32 ole32 uuid)
  add_test(NAME jojo_win32_image_selection_tests COMMAND jojo_win32_image_selection_tests)
  set_tests_properties(jojo_win32_image_selection_tests PROPERTIES TIMEOUT 45)

  add_executable(jojo_win32_presentation_tests tests/test_win32_presentation.cpp src/app_win32/presentation_host.cpp)
  target_compile_definitions(jojo_win32_presentation_tests PRIVATE UNICODE _UNICODE _WIN32_WINNT=0x0A00 WINVER=0x0A00)
  target_link_libraries(jojo_win32_presentation_tests PRIVATE jojo_core d3d11 dxgi)
  add_test(NAME jojo_win32_presentation_tests COMMAND jojo_win32_presentation_tests)

  add_executable(jojo_win32_input_tests tests/test_win32_input.cpp)
  target_compile_definitions(jojo_win32_input_tests PRIVATE UNICODE _UNICODE _WIN32_WINNT=0x0A00 WINVER=0x0A00)
  target_link_libraries(jojo_win32_input_tests PRIVATE jojo_win32_input_host)
  add_test(NAME jojo_win32_input_tests COMMAND jojo_win32_input_tests)
endif()

function(add_jojo_test target source)
  add_executable(${target} ${source})
  target_link_libraries(${target} PRIVATE jojo_core)
  add_test(NAME ${target} COMMAND ${target})
endfunction()

add_jojo_test(jojo_tests tests/test_main.cpp)
add_jojo_test(jojo_iso_tests tests/test_iso9660.cpp)
add_jojo_test(jojo_media_tests tests/test_disc_media.cpp)
add_jojo_test(jojo_ps1_system_cnf_tests tests/test_ps1_system_cnf.cpp)
add_jojo_test(jojo_ps1_exe_tests tests/test_ps1_exe.cpp)
add_jojo_test(jojo_ps1_manifest_tests tests/test_ps1_manifest.cpp)
add_jojo_test(jojo_ps1_installation_tests tests/test_ps1_installation.cpp)
add_jojo_test(jojo_ps1_conversion_tests tests/test_ps1_conversion.cpp)
add_jojo_test(jojo_ps1_runtime_installation_tests tests/test_ps1_runtime_installation.cpp)
add_jojo_test(jojo_ps1_memory_bus_tests tests/test_ps1_memory_bus.cpp)
add_jojo_test(jojo_ps1_executable_loader_tests tests/test_ps1_executable_loader.cpp)
add_jojo_test(jojo_ps1_boot_runtime_tests tests/test_ps1_boot_runtime.cpp)
add_jojo_test(jojo_ps1_hle_bios_tests tests/test_ps1_hle_bios.cpp)
add_jojo_test(jojo_ps1_changeclearrcnt_tests tests/test_ps1_changeclearrcnt.cpp)
add_jojo_test(jojo_ps1_96_remove_tests tests/test_ps1_96_remove.cpp)
add_jojo_test(jojo_ps1_diagnostic_frontier_tests tests/test_ps1_diagnostic_frontier.cpp)
add_jojo_test(jojo_ps1_max3_explorer_tests tests/test_ps1_max3_explorer.cpp)
add_jojo_test(jojo_ps1_boot_report_io_tests tests/test_ps1_boot_report_io.cpp)
add_jojo_test(jojo_ps1_local_evidence_tests tests/test_ps1_local_evidence.cpp)
add_jojo_test(jojo_mips_decoder_tests tests/test_mips_decoder.cpp)
add_jojo_test(jojo_r3000a_integer_tests tests/test_r3000a_integer.cpp)
add_jojo_test(jojo_r3000a_exception_tests tests/test_r3000a_exceptions.cpp)
add_jojo_test(jojo_r3000a_hilo_tests tests/test_r3000a_hilo.cpp)
add_jojo_test(jojo_r3000a_control_flow_tests tests/test_r3000a_control_flow.cpp)
add_jojo_test(jojo_r3000a_memory_tests tests/test_r3000a_memory.cpp)
add_jojo_test(jojo_r3000a_unaligned_tests tests/test_r3000a_unaligned.cpp)
add_jojo_test(jojo_r3000a_cop0_tests tests/test_r3000a_cop0.cpp)
add_jojo_test(jojo_r3000a_boundary_tests tests/test_r3000a_boundary.cpp)
add_jojo_test(jojo_r3000a_init_tests tests/test_r3000a_init.cpp)
add_jojo_test(jojo_presentation_tests tests/test_presentation.cpp)
add_jojo_test(jojo_semver_tests tests/test_semver.cpp)
add_jojo_test(jojo_sha256_tests tests/test_sha256.cpp)
add_jojo_test(jojo_mod_runtime_tests tests/test_mod_runtime.cpp)
add_jojo_test(jojo_m5_settings_input_tests tests/test_m5_settings_input.cpp)
add_jojo_test(jojo_training_tests tests/test_training.cpp)
add_jojo_test(jojo_rollback_tests tests/test_rollback.cpp)
add_jojo_test(jojo_online_session_tests tests/test_online_session.cpp)
add_jojo_test(jojo_mod_policy_tests tests/test_mod_policy.cpp)

function(add_jojo_native_mod_fixture target mod_id)
  add_library(${target} SHARED tests/fixtures/test_native_mod.cpp)
  target_include_directories(${target} PRIVATE src)
  target_compile_definitions(${target} PRIVATE JOJO_TEST_NATIVE_MOD_ID=\"${mod_id}\")
endfunction()

add_jojo_native_mod_fixture(jojo_native_mod_fixture_first native.first)
add_jojo_native_mod_fixture(jojo_native_mod_fixture_second native.second)
add_jojo_native_mod_fixture(jojo_native_mod_fixture_failure native.failure)
target_compile_definitions(jojo_native_mod_fixture_failure PRIVATE JOJO_TEST_NATIVE_MOD_LOAD_RESULT=7)
add_jojo_native_mod_fixture(jojo_native_mod_fixture_bad_abi native.badabi)
target_compile_definitions(jojo_native_mod_fixture_bad_abi PRIVATE JOJO_TEST_NATIVE_MOD_ABI=2)
add_jojo_native_mod_fixture(jojo_native_mod_fixture_no_export native.noexport)
target_compile_definitions(jojo_native_mod_fixture_no_export PRIVATE JOJO_TEST_NATIVE_MOD_NO_EXPORT=1)

add_executable(jojo_native_mod_loader_tests tests/test_native_mod_loader.cpp)
target_link_libraries(jojo_native_mod_loader_tests PRIVATE jojo_core)
add_dependencies(jojo_native_mod_loader_tests
  jojo_native_mod_fixture_first
  jojo_native_mod_fixture_second
  jojo_native_mod_fixture_failure
  jojo_native_mod_fixture_bad_abi
  jojo_native_mod_fixture_no_export)
add_test(NAME jojo_native_mod_loader_tests COMMAND jojo_native_mod_loader_tests
  "$<TARGET_FILE:jojo_native_mod_fixture_first>"
  "$<TARGET_FILE:jojo_native_mod_fixture_second>"
  "$<TARGET_FILE:jojo_native_mod_fixture_failure>"
  "$<TARGET_FILE:jojo_native_mod_fixture_bad_abi>"
  "$<TARGET_FILE:jojo_native_mod_fixture_no_export>")

# Optional PSXRecomp runtime. This target consumes game C generated locally
# from the user's own PS1 disc; it never stores the disc, extracted EXE, or
# generated game sources in this repository.
option(JOJO_BUILD_PSXRECOMP_RUNTIME
  "Build the PSXRecomp SDL runtime from locally generated PS1 game C" OFF)
set(JOJO_PSXRECOMP_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/external/psxrecomp" CACHE PATH
  "Path to the pinned PSXRecomp framework checkout")
set(JOJO_PSXRECOMP_GAME_PROJECT "" CACHE PATH
  "Path to a local PSXRecomp project containing game.toml and generated game C")
set(JOJO_PSXRECOMP_BOOT_EXE "SLUS_010.60" CACHE STRING
  "Boot executable stem used by the local PSXRecomp project")

if(JOJO_BUILD_PSXRECOMP_RUNTIME)
  get_filename_component(_jojo_psxrecomp_root "${JOJO_PSXRECOMP_ROOT}" ABSOLUTE)
  get_filename_component(_jojo_psxrecomp_game "${JOJO_PSXRECOMP_GAME_PROJECT}" ABSOLUTE)

  if(NOT EXISTS "${_jojo_psxrecomp_root}/runtime/runtime.cmake")
    message(FATAL_ERROR
      "JOJO_BUILD_PSXRECOMP_RUNTIME=ON but PSXRECOMP_ROOT is invalid: ${_jojo_psxrecomp_root}")
  endif()
  if(NOT EXISTS "${_jojo_psxrecomp_game}/game.toml")
    message(FATAL_ERROR
      "JOJO_BUILD_PSXRECOMP_RUNTIME=ON requires a local game project with game.toml: ${_jojo_psxrecomp_game}")
  endif()

  set(_jojo_game_generated "${_jojo_psxrecomp_game}/generated")
  set(_jojo_game_dispatch "${_jojo_game_generated}/${JOJO_PSXRECOMP_BOOT_EXE}_dispatch.c")
  set(_jojo_game_full_glob "${_jojo_game_generated}/${JOJO_PSXRECOMP_BOOT_EXE}_full_*.c")
  file(GLOB _jojo_game_full CONFIGURE_DEPENDS "${_jojo_game_full_glob}")

  if(NOT EXISTS "${_jojo_game_dispatch}" OR NOT _jojo_game_full)
    message(FATAL_ERROR
      "The local PSXRecomp project has no complete generated game C for ${JOJO_PSXRECOMP_BOOT_EXE}. "
      "Expected ${_jojo_game_dispatch} and one or more full C shards matching ${_jojo_game_full_glob}. "
      "Run the local PSXRecomp Generate step first.")
  endif()

  # game.toml's [game].exe path points at the extracted PS-X EXE. Preserve
  # that relative layout next to the built runtime so the framework can open
  # the same boot image it used for code generation.
  file(STRINGS "${_jojo_psxrecomp_game}/game.toml" _jojo_exe_setting
    REGEX "^exe[ ]*=")
  if(NOT _jojo_exe_setting)
    message(FATAL_ERROR "The local game.toml has no [game].exe setting.")
  endif()
  string(REGEX REPLACE
    "^exe[ ]*=[ ]*\"([^\"]+)\".*$"
    "\\1" _jojo_game_exe_rel "${_jojo_exe_setting}")
  if("${_jojo_game_exe_rel}" STREQUAL "${_jojo_exe_setting}")
    message(FATAL_ERROR "Could not parse the [game].exe path from local game.toml.")
  endif()
  file(TO_CMAKE_PATH "${_jojo_game_exe_rel}" _jojo_game_exe_rel)
  if(NOT IS_ABSOLUTE "${_jojo_game_exe_rel}")
    set(_jojo_game_exe_source "${_jojo_psxrecomp_game}/${_jojo_game_exe_rel}")
    if(NOT EXISTS "${_jojo_game_exe_source}")
      message(FATAL_ERROR
        "game.toml refers to ${_jojo_game_exe_rel}, but the extracted PS-X EXE is missing at "
        "${_jojo_game_exe_source}. Re-run the local disc probe before building.")
    endif()
  endif()

  if(NOT CMAKE_C_COMPILER_LOADED)
    enable_language(C)
  endif()

  # This first native runtime is deliberately offline and does not add the
  # framework's optional GUI launcher or Vulkan renderer. The PSXRecomp root
  # is a separately pinned checkout; the local project contains only generated
  # code and game.toml derived from the user's own disc.
  set(PSXRECOMP_ROOT "${_jojo_psxrecomp_root}" CACHE PATH
    "Path to PSXRecomp framework" FORCE)
  set(PSX_RECOMP_UI OFF CACHE BOOL "Disable the optional recomp-ui launcher" FORCE)
  set(PSX_NETPLAY OFF CACHE BOOL "Disable online play for the first offline build" FORCE)
  set(PSX_REWIND OFF CACHE BOOL "Disable rewind for the first offline build" FORCE)
  set(PSX_ENABLE_VULKAN OFF CACHE BOOL "Disable optional Vulkan renderer in the initial Windows build" FORCE)

  # PSXRecomp's multi-config version stamp is one file in the build root.
  # Its default uses a Debug/Release generator expression, which makes CMake
  # reject multiple contents for that one output. This project supplies one
  # stable release identity from its own project() version instead.
  if("${PSX_GAME_VERSION}" STREQUAL "")
    set(PSX_GAME_VERSION "${PROJECT_VERSION}" CACHE STRING
      "PSXRecomp runtime version pin for this JOJO-Recompiled build" FORCE)
  endif()

  include("${PSXRECOMP_ROOT}/runtime/runtime.cmake")

  psxrecomp_add_game_runtime(jojo_psxrecomp_runtime
    GEN_MARKER "${_jojo_game_dispatch}"
    GEN_FULL_GLOB "${_jojo_game_full_glob}"
    WINDOW_TITLE "JoJo's Bizarre Adventure: Heritage for the Future"
    EXE_NAME "JOJO-Recompiled-PSX"
    DEFAULT_GAME_CONFIG_PATH "game.toml"
    MAX_PLAYERS 2
    PRELOADED_MODS_DIR NONE
  )

  # The framework runtime is maintained as C++17. The rest of this repository
  # uses C++20, but letting that directory-wide default leak into the framework
  # changes u8 literals to char8_t and breaks its std::string interfaces.
  set_target_properties(jojo_psxrecomp_runtime PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
    CXX_EXTENSIONS OFF
  )

  # The pinned framework enables MSVC's experimental C11 atomics flag for
  # audio_trace.c, but these additional runtime sources also include
  # <stdatomic.h>. Keep the opt-in scoped to those C files, not C++ sources.
  if(MSVC)
    set_property(SOURCE
      "${PSXRECOMP_ROOT}/runtime/src/guest_tty.c"
      "${PSXRECOMP_ROOT}/runtime/src/render_thread.c"
      "${PSXRECOMP_ROOT}/runtime/src/gpu_gl_renderer.c"
      "${PSXRECOMP_ROOT}/runtime/src/starvation_ring.c"
      APPEND PROPERTY COMPILE_OPTIONS /experimental:c11atomics
    )
  endif()

  foreach(_jojo_runtime_config IN ITEMS game.toml game_options.toml)
    if(EXISTS "${_jojo_psxrecomp_game}/${_jojo_runtime_config}")
      add_custom_command(TARGET jojo_psxrecomp_runtime POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
          "${_jojo_psxrecomp_game}/${_jojo_runtime_config}"
          "$<TARGET_FILE_DIR:jojo_psxrecomp_runtime>/${_jojo_runtime_config}"
        COMMENT "Staging local ${_jojo_runtime_config} beside JOJO-Recompiled-PSX"
        VERBATIM)
    endif()
  endforeach()

  if(NOT IS_ABSOLUTE "${_jojo_game_exe_rel}")
    get_filename_component(_jojo_game_exe_dir "${_jojo_game_exe_rel}" DIRECTORY)
    add_custom_command(TARGET jojo_psxrecomp_runtime POST_BUILD
      COMMAND ${CMAKE_COMMAND} -E make_directory
        "$<TARGET_FILE_DIR:jojo_psxrecomp_runtime>/${_jojo_game_exe_dir}"
      COMMAND ${CMAKE_COMMAND} -E copy_if_different
        "${_jojo_game_exe_source}"
        "$<TARGET_FILE_DIR:jojo_psxrecomp_runtime>/${_jojo_game_exe_rel}"
      COMMENT "Staging extracted PS-X boot executable beside JOJO-Recompiled-PSX"
      VERBATIM)
  endif()
endif()
