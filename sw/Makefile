# Copyright (C) 2025, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

RM = rm -rf

ZEPHYR=$(HOME)/zephyrproject
ZEPHYR_BASE=$(ZEPHYR)/zephyr

.PHONY: help
help:
	@echo 'Usage:'
	@echo ''
	@echo '  make elf'
	@echo '    Generate Zephyr software application.'
	@echo ''
	@echo '  make clean'
	@echo '    Clean runs'
	@echo ''

.PHONY: all
all: elf

.PHONY: elf

elf: build/zephyr/zephyr.elf

# build the zephyr firmware using local configuration and installed mbv32 board definition
build/zephyr/zephyr.elf : src/main.c app.overlay prj.conf build/sdt/system-top.dts
	. $(ZEPHYR)/.venv/bin/activate && ZEPHYR_BASE=$(ZEPHYR_BASE) west build -p -b mbv32 .

# Update the installed mbv32 board definition with xsa from this design.
# The lopper implementation does not currently (Oct-2025) support out of tree board and soc definitions
build/sdt/system-top.dts : ../hw/build/scu35_zephyr_rtos_io_trd.xsa
	sdtgen -eval 'set_dt_param -dir $(@D) -xsa $<; generate_sdt'
	. $(ZEPHYR)/.venv/bin/activate && ZEPHYR_BASE=$(ZEPHYR_BASE) LOPPER_DTC_FLAGS="-b 0 -@" west lopper-command -p microblaze_riscv_0 -s $@ -w $(ZEPHYR_BASE)

.PHONY: clean
clean:
	$(RM) build
