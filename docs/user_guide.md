<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>SCU35 Zephyr RTOS IO Technical Reference Design (TRD)</h1>
    </td>
  </tr>
</table>

# User Guide

- [Introduction](#introduction)
- [Prerequisites](#prerequisites)
- [Getting started](#getting-started)
- [References](#references)

## Introduction

The SCU35 Zephyr&trade; RTOS IO TRD demonstrates how to run Zephyr on the MicroBlaze V Processor.  This supplements the information in our [wiki](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3257466965/Zephyr+OS) with an example.  This document describes how to use and build the design, technical details of the design can be found in a separate document at *SCU35 Zephyr RTOS IO Targeted Reference Design (TRD) Design Details* ([XD350](https://docs.amd.com/access/sources/ftml/map?Doc_Version=2025.2%20English&url=xd350-scu35-zephyr-trd-dd)).

This design is not intended to be the most simple example possible.  For a simpler example of running Zephyr, you can turn to our MicroBlaze V Configurable Example Design built into Vivado.  You can generate this design for the SCU35 board, export the hardware and follow the instructions on the [wiki](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3257466965/Zephyr+OS) to import the hardware into your Zephyr config and run test programs.

The files for this design are at [github.com/Xilinx/scu35-zephyr-rtos-io-trd](https://github.com/Xilinx/scu35-zephyr-rtos-io-trd).

## Prerequisites

In additional to the SCU35 development board, usb cable and power supply you may want to add the CAN SPI Click modules - [MIKROE-986](https://www.mikroe.com/can-spi-33v-click) from Mikroe.  These need to be installed in the click slots before power on and interconnected as shown below.

## Getting started

We provide a pre-built image in the repo to get you started without needing to build the design yourself.  This document is divided into usage section and build section.  This is the usage section, you can find the section on building the design below.

### Download the device image

Before programming the device use a terminal emulator to open UARTB on the board at 115200 baud.  This will let you see Zephyr boot after the device is programmed.

In the prebuilt folder you will find a PDI file.  The device image can be programmed to the fpga where it will be cleared on power cycle or to the onboard QSPI flash device for persistent usage.  Details on using hardware manager to program device images can be found in [UG908](https://docs.amd.com/r/en-US/ug908-vivado-programming-debugging/Programming-the-Device).

### First steps

Once the image is downloaded the processor will come out of reset and you will see a boot message in your terminal emulator.  The date in the message may vary.  You will also see the led_thread start and the leds show a simple color chase.

```
*** Booting Zephyr OS build xilinx_v2024.2-111-g986cf11c05ea ***
AMD SCU35>
```

You will also see some messages about hardware initialization.  These will vary depending on whether the optional click modules are installed.

If you type *help* you can see the features available in the Zephyr shell, we will cover a few of them in depth here.

```
AMD SCU35>help
Please press the <Tab> button to see all available commands.
You can also use the <Tab> button to prompt or auto-complete all commands or its subcommands.
You can try to call commands with <-h> or <--help> parameter for more information.

Shell supports following meta-keys:
  Ctrl + (a key from: abcdefklnpuw)
  Alt  + (a key from: bf)
Please refer to shell documentation for more details.

Available commands:
  can      : CAN controller commands
  clear    : Clear screen.
  device   : Device commands
  devmem   : Read/write physical memory
            Usage:
            Read memory at address with optional width:
            devmem address [width]
            Write memory at address with mandatory width and value:
            devmem address <width> <value>
  eeprom   : EEPROM shell commands
  gpio     : GPIO commands
  help     : Prints the help message.
  history  : Command history.
  kernel   : Kernel commands
  rem      : Ignore lines beginning with 'rem '
  resize   : Console gets terminal screen size or assumes default in case the
            readout fails. It must be executed after each terminal width change
            to ensure correct text display.
  retval   : Print return value of most recent command
  sensor   : Sensor commands
  shell    : Useful, not Unix-like shell commands.
AMD SCU35>
```

### GPIO

The led_thread is using four of the five onboard RGB LEDs, the remaining one will be used to show the gpio commands.

First type *gpio info* to show a list of all the gpi devices in the configuration.  Many of these show twice, a generic GPIO entry and a named entry.  These names are specified in the device tree.

```
AMD SCU35>gpio info
  Line         Reserved Device           Pin
.
.
   LED0_BLUE             LED0              2
   LED0_GREEN            LED0              1
   LED0_RED              LED0              0
   LED1_BLUE             LED1              2
   LED1_GREEN            LED1              1
   LED1_RED              LED1              0
   LED2_BLUE             LED2              2
   LED2_GREEN            LED2              1
   LED2_RED              LED2              0
   LED3_BLUE             LED3              2
   LED3_GREEN            LED3              1
   LED3_RED              LED3              0
   LED4_BLUE             LED4              2
   LED4_GREEN            LED4              1
   LED4_RED              LED4              0
.
.
```

#### GPIO Outputs

LED0-LED3 are used by the led_thread, we will use LED4. This command will light the green pixel, you can use the same command to control the other colors.

```
AMD SCU35>gpio set LED4 LED4_GREEN 1
```

To turn it off use

```
AMD SCU35>gpio set LED4 LED4_GREEN 0
```

These GPIO commands are very useful for board bringup.  With just the device tree configuration you can name and control the IO on your board.

#### GPIO Inputs

You can also use gpio commands to read inputs.

```
AMD SCU35>gpio get BUTTONS BUTTON_C
0
```

Now repeat the command while holding the center button in the 5 button array.

```
AMD SCU35>gpio get BUTTONS BUTTON_C
1
```

Note that, despite the schematic showing the buttons pull low when pressed, we are able to specify them as GPIO_ACTIVE_LOW in the device tree.  Thus they read as 1 at the gpio layer.

### I2C EEPROM

We can read and write to the onboard EEPROM using the shell.

```
AMD SCU35>eeprom read eeprom@50 4096 16
Reading 16 bytes from EEPROM, offset 4096...
00000000: ff ff ff ff ff ff ff ff  ff ff ff ff ff ff ff ff |........ ........|
```

and write

```
AMD SCU35>eeprom write eeprom@50 4096 0xc 0xa 0xf 0xe
Writing 4 bytes to EEPROM...
Verifying...
Verify OK
```

and read back

```
AMD SCU35>eeprom read eeprom@50 4096 16
Reading 16 bytes from EEPROM, offset 4096...
00001000: 0c 0a 0f 0e ff ff ff ff  ff ff ff ff ff ff ff ff |........ ........|
```

### Further exploration

The PMODs and onboard accelerometer are both configured in the shell ready to use.

## Building the design

This section currently supports a linux operating system enviroment only.

### Prerequisities

- Download and install Vivado 2025.2
- Folow the steps at [Zephyr Getting Started Wiki](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3264643073/Zephyr+Getting+Started+Guide) to install the AMD Zephyr repo.

### Building both hardware and software

The complete build flow carries out these steps

- Synthesize hardware
- Export xsa hardware definitions
- Update Zephyr soc and board definitions for mbv32 board from exported hardware
- Build Zephyr application using west (as per the guide linked above)
- Complete the hardware build using the .elf file generate by Zephyr for blockram initialization

#### Synthesize Hardware

```
demouser@demopc:~/git/PPTM/scu35-zephyr-rtos-io-trd$ make all
make -C hw xsa
make[1]: Entering directory 'scu35-zephyr-rtos-io-trd/hw'
/tools/Xilinx/2025.2/Vivado/bin/vivado -mode batch -notrace -source scripts/main.tcl -tclargs -jobs 8
.
.
```

#### Export XSA hardware definitions

```
[Mon Oct 20 14:36:51 2025] synth_1 finished
wait_on_runs: Time (s): cpu = 00:21:56 ; elapsed = 00:04:32 . Memory (MB): peak = 3131.734 ; gain = 0.000 ; free physical = 32836 ; free virtual = 54032
INFO: [Project 1-1918] Creating Hardware Platform: scu35_zephyr_rtos_io_trd.xsa ...
.
.
```

#### Update Zephyr SoC and Board definitions

```
make -C sw elf
make[1]: Entering directory 'scu35-zephyr-rtos-io-trd/sw'
sdtgen -eval 'set_dt_param -dir build/sdt -xsa ../hw/build/scu35_zephyr_rtos_io_trd.xsa; generate_sdt'
INFO: [Hsi 55-2053] elapsed time for repository (/tools/Xilinx/prod/2025.2/Vivado/data/embeddedsw) loading 0 seconds
. ~/zephyrproject/.venv/bin/activate && ZEPHYR_BASE=~/zephyrproject/zephyr LOPPER_DTC_FLAGS="-b 0 -@" west lopper-command -p microblaze_riscv_0 -s build/sdt/system-top.dts -w ~/zephyrproject/zephyr
.
.
```

#### Build Zephyr Application

```
. ~/zephyrproject/.venv/bin/activate && ZEPHYR_BASE=~/zephyrproject/zephyr west build -p -b mbv32 .
-- west build: generating a build system
Loading Zephyr default modules (Zephyr base).
.
.
[173/173] Linking C executable zephyr/zephyr.elf
Memory region         Used Size  Region Size  %age Used
             ROM:      127744 B       128 KB     97.46%
             RAM:       29504 B        64 KB     45.02%
        IDT_LIST:          0 GB         2 KB      0.00%
Generating files from sw/build/zephyr/zephyr.elf for board: mbv32
```

#### Complete the hardware build

```
make -C hw pdi
make[1]: Entering directory 'scu35-zephyr-rtos-io-trd/hw'
/tools/Xilinx/2025.2/Vivado/bin/vivado -mode batch -notrace -source scripts/add_elf.tcl -tclargs -jobs 8
.
.
```

## References

1. [AMD Spartan UltraScale+ FPGA](https://www.amd.com/en/products/adaptive-socs-and-fpgas/fpga/spartan-ultrascale-plus.html)

2. UltraScale+ FPGAs Product Selection Guide ([XMP103](https://docs.amd.com/go/en-US/ultrascale-plus-fpga-product-selection-guide))

3. [AMD MicroBlaze V Processor](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/microblaze-v.html)

4. MicroBlaze V Processor Reference Guide ([UG1629](https://docs.amd.com/access/sources/dita/map?isLatest=true&url=ug1629-microblaze-v-user-guide&ft:locale=en-US))

5. [Vivado Design Suite](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado.html)

6. [Design Hubs](https://docs.amd.com/p/design-hubs)

7. [Zephyr Getting Started Wiki](https://xilinx-wiki.atlassian.net/wiki/spaces/A/pages/3264643073/Zephyr+Getting+Started+Guide)

<hr class="sphinxhide">

<p class="sphinxhide" align="center"><sub>Copyright © 2025-2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
