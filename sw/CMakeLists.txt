# Copyright (C) 2025, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

set (EXTRA_DTC_OVERLAY_FILE app.overlay)

cmake_minimum_required(VERSION 3.20.0)

find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})

project(scu35_zephyr_rtos_io_trd)

FILE(GLOB app_sources src/*.c)
target_sources(app PRIVATE ${app_sources})
