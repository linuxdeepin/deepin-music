cmake_minimum_required(VERSION 3.10)

project(deepin-music)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_EXPORT_COMPILE_COMMANDS on)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

if (CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -std=c++17")
endif()

# 编译加固
if(CMAKE_BUILD_TYPE STREQUAL "Release")
    message("Enable build hardening.")

    set(CMAKE_VERBOSE_MAKEFILE ON)

    set(HARDENING_FLAGS "-Wdate-time -D_FORTIFY_SOURCE=2 -g -O2 -ffile-prefix-map=${CMAKE_SOURCE_DIR}=. -fstack-protector-strong -fstack-clash-protection -Wformat -Werror=format-security")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${HARDENING_FLAGS}")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} ${HARDENING_FLAGS}")
    if (NOT WIN32)
        set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,-z,relro -Wl,-z,now")
    endif()
endif()

# 编译优化参数
# Compiler options go to CMAKE_<LANG>_FLAGS and linker options (-Wl,...) to the
# per-target-kind linker flags, so the shared library gets the same linker
# options as the executable and compile commands carry no linker options.
if (NOT CMAKE_BUILD_TYPE STREQUAL "Debug")
    if (CMAKE_HOST_SYSTEM_PROCESSOR MATCHES "mips64")
        set(OPT_COMPILE_FLAGS "-O3 -fPIE -ffunction-sections -fdata-sections -ftree-vectorize -march=loongson3a -mhard-float -mno-micromips -mno-mips16 -flax-vector-conversions -mloongson-ext2 -mloongson-mmi")
        set(OPT_LINK_FLAGS "-Wl,-O1 -Wl,--as-needed -Wl,-E -Wl,--gc-sections -Wl,-z,noexecstack")
    elseif (WIN32)
        # Windows: -Wl,-E (export-dynamic) not supported, use -Wl,--export-all-symbols if needed
        set(OPT_COMPILE_FLAGS "-O3 -fPIE -ffunction-sections -fdata-sections")
        set(OPT_LINK_FLAGS "-Wl,-O1 -Wl,--as-needed -Wl,--gc-sections")
    else()
        set(OPT_COMPILE_FLAGS "-O3 -fPIE -ffunction-sections -fdata-sections")
        set(OPT_LINK_FLAGS "-Wl,-O1 -Wl,--as-needed -Wl,-E -Wl,--gc-sections")
    endif()
    string(APPEND CMAKE_CXX_FLAGS " ${OPT_COMPILE_FLAGS}")
    string(APPEND CMAKE_C_FLAGS " ${OPT_COMPILE_FLAGS}")
    string(APPEND CMAKE_EXE_LINKER_FLAGS " ${OPT_LINK_FLAGS} -pie")
    string(APPEND CMAKE_SHARED_LINKER_FLAGS " ${OPT_LINK_FLAGS}")
    string(APPEND CMAKE_MODULE_LINKER_FLAGS " ${OPT_LINK_FLAGS}")
endif()

# Optional link-time optimization (off by default; packagers can enable it).
option(ENABLE_LTO "Enable link-time optimization for non-Debug builds" OFF)
get_property(IS_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if (ENABLE_LTO AND (IS_MULTI_CONFIG OR NOT CMAKE_BUILD_TYPE STREQUAL "Debug"))
    include(CheckIPOSupported)
    check_ipo_supported(RESULT LTO_SUPPORTED OUTPUT LTO_ERROR LANGUAGES C CXX)
    if (LTO_SUPPORTED)
        message("Enable link-time optimization.")
        if (IS_MULTI_CONFIG)
            # CMAKE_BUILD_TYPE is unused here: enable IPO per configuration so
            # Debug stays without LTO.
            foreach (cfg RELEASE RELWITHDEBINFO MINSIZEREL)
                set(CMAKE_INTERPROCEDURAL_OPTIMIZATION_${cfg} ON)
            endforeach()
        else()
            set(CMAKE_INTERPROCEDURAL_OPTIMIZATION ON)
        endif()
    else()
        message(WARNING "LTO requested but not supported: ${LTO_ERROR}")
    endif()
endif()

include_directories(${PROJECT_BINARY_DIR})
include_directories(${PROJECT_SOURCE_DIR})

configure_file(${PROJECT_SOURCE_DIR}/config.h.in ${PROJECT_BINARY_DIR}/config.h @ONLY)

# 单元测试覆盖率：Debug 构建时为所有目标开启 gcov 插桩，供 lcov/gcov 统计被测库（dmusic）的行覆盖率
if (CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fprofile-arcs -ftest-coverage -g")
endif()

# Application
add_subdirectory(src)

# Unit Tests
if (CMAKE_BUILD_TYPE STREQUAL "Debug")
    add_subdirectory(tests)
endif()

