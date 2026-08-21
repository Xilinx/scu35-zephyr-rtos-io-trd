<table class="sphinxhide" style="width:100%;">
  <tr>
    <td align="center">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/logo-white-text.png">
        <img alt="AMD logo" src="https://raw.githubusercontent.com/Xilinx/Image-Collateral/main/xilinx-logo.png" width="30%">
      </picture>
      <h1>SCU35 Zephyr&reg; RTOS IO Technical Reference Design (TRD) Design Details</h1>
    </td>
  </tr>
</table>

# Design Details

- [Introduction](#introduction)
- [Design Overview](#design-overview)
  - [Hardware Design Overview](#hardware-design-overview)
  - [Software Design Overview](#software-design-overview)
- [Hardware Design Details](#hardware-design-details)
- [Software Design Details](#software-design-details)
  - [Zephyr CMakeLists.txt build script](#zephyr-cmakeliststxt-build-script)
  - [Zephyr prj.conf configuration script](#zephyr-prjconf-configuration-script)
  - [Zephyr app.overlay device tree overlay](#zephyr-appoverlay-device-tree-overlay)

## Introduction

This document describes the design details of the SCU35 Zephyr RTOS IO Technical Reference Design (TRD).  It is complimentary to the *SCU35 Zephyr RTOS IO Targeted Reference Design (TRD) User Guide* ([XD345](https://docs.amd.com/access/sources/ftml/map?Doc_Version=2025.2%20English&url=xd345-scu35-zephyr-trd-ug)).

## Spartan UltraScale+ FPGA Overview

The Spartan UltraScale+ device is an FPGA built on the 16 nm FinFET UltraScale architecture. The following figure shows a high-level block diagram of the device architecture.

![Spartan UltraScale+ Block Diagram](./spartan_usplus_block.png)
> *Figure 1*: Spartan UltraScale+ Block Diagram

The following summarizes the key features of the Spartan UltraScale+ device:

- Memory Controller
- Integrated PCIe® support
- MIPI support
- GTH Transceivers
- Platform Management Controller (PMC)
- High-Performance I/O (HPIO) with voltage support from 1.0V to 1.8V
- High-Density I/O (HDIO) with voltage support from 1.2V to 3.3V

## SCU35 Spartan UltraScale+ Evaluation Board Overview

The AMD SCU35 Evaluation Kit is a development platform based on the AMD Spartan UltraScale+ FPGA family. The SCU35 evaluation kit targets industrial, medical, data center, and wired & wireless applications that need I/O expansion and Board Management capabilities. It offers flexibility to connect various sensors and peripherals and is out-of-the box ready for developers with varying FPGA experience.

The core of the SCU35 evaluation board is the Spartan UltraScale+ SU35P FPGA.  The SU35P FPGA is part of the Spartan UltraScale+ family, with an architecture combining high I/O, low power consumption, and state-of-the-art security features.

![SCU35](./SCU35_Board_Front_Face.png)
> *Figure 2*: SCU35 Image

I/O expansion is offered through

- Two MikroE Click Ports
- One HSIO connector
- One Arduino Shield I/O Expansion Interface provides access to 14 digital I/O and 6 analog I/O
- Four Pmod for GPIO connectivity
- Two Raspberry Pi HAT I/O Expansion for interfacing developer friendly accessories
- One MII 10/100 Ethernet RJ-45 interface
- 64 Mb of external Infineon HyperRAM memory to enable software applications that are too large to fit in the SU35P FPGA Block RAM
- On-board accelerometer is a three-axis linear device targeted for industrial applications.
- On-board INA700 devices are digital power monitors specifically designed for current sensing applications.
- Several other Control & User GPIO are provided through LEDs, push buttons, switches, UART, JTAG and debug headers

The Spartan UltraScale+ SCU35 evaluation board, along with Vivado and Vitis tools offer a total platform for rapid development out of the box.

## Design Overview

### Hardware Design Overview

The hardware design was created for the AMD SCU35 Evaluation Board.  This board contains an SU35P Spartan UltraScale+ FPGA.  You can learn more about this board on the [product page](https://www.amd.com/en/products/adaptive-socs-and-fpgas/evaluation-boards/scu35.html).

The hardware design was created using the Vivado&trade; IP Integrator.  IP Integrator makes creating designs for evaluation boards simple by making most of the common IO available to add to a design by drag-and-drop.

This design contains a MicroBlaze&trade; V RISC-V compatible processor IP, memory and IO.  Some important features of the design are

- Uses all 192KBytes of block ram in the SU35P for the processor so we can show as many Zephyr features as possible
- Includes an AXI Timer and Interrupt controller as required when using Zephyr on the MicroBlaze V Processor.
- Makes all 4 onboard i2c interfaces on the board available to the processor
- Makes all 4 PMOD interface connectors available to the processor
- Makes 2 of the 3 UARTs available to the processor
- Makes both of the Click\trade; interface connectors available to the processor as SPI interfaces[^1]
- Makes all 5 onboard RGB LEDs available to the processor
- Makes all 5 push buttons available to the processor
- Meets timing easily with the processor clock at 200MHz but can be run faster
- All available interrupts are connected back to the interrupt controller

All peripherals are connected to the processor with the AXI-lite bus standard using the AXI SmartConnect IP.

[^1]: The design supports two optional 3.3V CAN SPI Click Modules (Mikroe P/N MIKROE-986)

### Software Design Overview

One of the key value propositions of the AMD Zephyr integration is our device tree generation mechanism.  The XSA file exported from Vivado is used to generate Zephyr soc and board definition device trees.  All the supported hardware described above is made available in the Zephyr board device tree.  When this is coupled with the Zephyr Shell, a great deal of functionality can be unleashed without writing any code.

## Hardware Design Details

### Memory layout

The SCU35 has a total of 48 BlockRam in the device.  These are used to generate two adjacent memory regions, 128KBytes at address 0x00000 and 64KBytes immediately above at 0x20000.  We do this because the Vivado updatemem utility can only initialize a power of two memory size (in bytes) - it can initialize 128KBytes but not 192KBytes.  The 128KByte block will be initialized with an elf file and used for code.  The 64KByte block will be used for data.

## Software Design Details

### Zephyr CMakeLists.txt build script

Zephyr uses cmake for builds.  Per project build configuration is placed in a local file named CMakeLists.txt - the design CMakeLists.txt can be found in the sw directory.  Here is a breakdown of some of its content.

This line adds a device tree overlay file to the design.  An overlay file allows additions and overrides to be made to the board and soc device trees.  More details on the content of the file are shown below.

```
set (EXTRA_DTC_OVERLAY_FILE app.overlay)
```

This tells Zephyr where to find its packages

```
find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})
```

Here we define and name our project

```
project(scu35_zephyr_rtos_io_trd)
```

Here we add custom C files, see below for more details.

```
FILE(GLOB app_sources src/*.c)
target_sources(app PRIVATE ${app_sources})
```

### Zephyr prj.conf configuration script

Zephyr uses KConfig for configuration.   Per project Zephyr configuration is placed in a local file named prj.conf - the design prj.conf file can be found in the sw directory.  Here is a breakdown of some of its content.

These lines enable and configure the Zephyr shell.  We're using it on the serial port, see the device tree below to determine which serial port.

```
CONFIG_SHELL=y
CONFIG_SHELL_BACKEND_SERIAL=y
CONFIG_SHELL_PROMPT_UART="AMD SCU35>"
```

The GPIO shell features let us manipulate gpio using shell commands, this is ideal for board bringup.

```
CONFIG_GPIO_SHELL=y
```

The kernel shell features provides access to basic kernel data like version, uptime, threads and other useful information.

```
CONFIG_KERNEL_SHELL=y
```

The i2c, eeprom and sensor shell features allow us to access i2c devices and specifically i2c eeproms using shell commands.  The SCU35 is using an AT24 compatible eeprom.

```
CONFIG_I2C=y
CONFIG_EEPROM=y
CONFIG_EEPROM_SHELL=y
CONFIG_EEPROM_AT24=y
```

The sensor shell features provide support for accessing sensors using device drivers and the shell

```
CONFIG_SENSOR=y
CONFIG_SENSOR_INFO=y
CONFIG_SENSOR_SHELL=y
```

Here we enable the device driver for the LIS2DE12 accelerometer

```
CONFIG_LIS2DE12=y
CONFIG_LIS2DE12_ENABLE_TEMP=y
```

Here we turn on the CAN and CAN shell features to enable sending and receiving CAN message if the click modules are installed.

```
CONFIG_CAN=y
CONFIG_STATS=y
CONFIG_CAN_SHELL=y
CONFIG_CAN_STATS=y
CONFIG_CAN_RX_TIMESTAMP=y
CONFIG_CAN_FD_MODE=y
CONFIG_CAN_DEFAULT_BITRATE_DATA=100000
```

The device shell feature provided access to device data on the console.

```
CONFIG_DEVICE_SHELL=y
```

We're maximising the amount of code we can use here so we strip the binary.  The Zephyr shell is great but it is very text heavy so it does consume quite a lot of memory.

```
CONFIG_BUILD_OUTPUT_STRIPPED=y
```

As above, we're splitting the code and data into separate memory blocks.  Zephyr supports this through eXecute In Place.

```
CONFIG_XIP=y
```

### Zephyr app.overlay device tree overlay

The device tree syntax and usage is a complicated topic to cover.  Some details are given here with links to more information.

The /chosen node is a special node used to define system-wide settings and link specific hardware peripherals to core Zephyr functionalities.  Here we define or override 4 important configuration items.  "zephyr,sram" is used to place the application ram region in the upper 64KByte region of blockram described above.  "zephyr,flash" is used to place the application code in the lower 128KByte region of blockram.  "stdout-path" and "zephyr,console" are used to separate stdout from the zephyr shell console by overriding the defaults in the board device tree.

```
chosen {
 zephyr,sram="/memory@20000";
 zephyr,flash = "/memory@0";
  stdout-path = "serial1:115200n8";
  zephyr,console = "serial1";
};
```

The gpio_keys node

```
gpio_keys {
 led0_red: led0_red {
     gpios = <&axi_gpio_4 0 GPIO_ACTIVE_HIGH>;
 };
.
.
};
```

This axi_iic_0 node defines a lis2de12 i2c device on the axi_iic_0 i2c bus.  It gives the i2c address as 0x18 and the interrupt as 0xc (12).

```
&axi_iic_0 {
 lis2de12: lis2de12@18 {
  status = "okay";
  compatible = "st,lis2de12";
  reg = <0x18>;
  interrupts = <0xc 2>;
  friendly-name = "SCU35 U18 Accelerometer";
 };
};
```

This axi_iic_1 node define an atmel,at24 compatible eeprom on the axi_iic_1 bus.  It gives the i2c address as 0x50 and size as 8k.

```
&axi_iic_1 {
 eeprom0: eeprom@50 {
  reg = <0x50>;
  size = <8192>;
  pagesize = <32>;
  address-width = <16>;
  timeout = <5>;
                compatible = "atmel,at24";
  status = "okay";
 };
};
```

The remaining axi_gpio_ lines all define and override for the board device tree that names the bits in each gpio port.

```
&axi_gpio_0 {
 gpio-line-names = "PMOD0_P1", "PMOD0_P2", "PMOD0_P3", "PMOD0_P4", "PMOD0_P5", "PMOD0_P6", "PMOD0_P7", "PMOD0_P8";
 label = "PMOD0";
};
```

This node adds a mcp2515 can controller to the above spi bus as a slave.  The interrupt is wired to a gpio that is also specified here.

```
&axi_quad_spi_1 {
        click_can_1: can@0 {
                compatible = "microchip,mcp2515";
                spi-max-frequency = <1000000>;
                status = "okay";
                reg = <0x0>;
                osc-freq = <10000000>;
                int-gpios = <&axi_gpio_7 0 GPIO_ACTIVE_LOW>;
                can-transceiver {
                        max-bitrate = <1000000>;
                };
        };
};
```

<hr class="sphinxhide">

<p class="sphinxhide" align="center"><sub>Copyright © 2025-2026 Advanced Micro Devices, Inc.</sub></p>

<p class="sphinxhide" align="center"><sup><a href="https://www.amd.com/en/legal/copyright.html">Terms and Conditions</a></sup></p>
