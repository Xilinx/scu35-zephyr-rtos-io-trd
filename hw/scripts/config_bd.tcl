# Copyright (C) 2025, Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

##################################################################
# DESIGN PROCs
##################################################################


# Hierarchical cell: microblaze_riscv_0_local_memory
proc create_hier_cell_microblaze_riscv_0_local_memory { parentCell nameHier } {

  variable script_folder

  if { $parentCell eq "" || $nameHier eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2092 -severity "ERROR" "create_hier_cell_microblaze_riscv_0_local_memory() - Empty argument(s)!"}
     return
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj

  # Create cell and set as current instance
  set hier_obj [create_bd_cell -type hier $nameHier]
  current_bd_instance $hier_obj

  # Create interface pins
  create_bd_intf_pin -mode MirroredMaster -vlnv xilinx.com:interface:lmb_rtl:1.0 DLMB

  create_bd_intf_pin -mode MirroredMaster -vlnv xilinx.com:interface:lmb_rtl:1.0 ILMB


  # Create pins
  create_bd_pin -dir I -type clk LMB_Clk
  create_bd_pin -dir I -type rst SYS_Rst

  # Create instance: dlmb_v10, and set properties
  set dlmb_v10 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_v10:3.0 dlmb_v10 ]
  set_property CONFIG.C_LMB_NUM_SLAVES {2} $dlmb_v10


  # Create instance: ilmb_v10, and set properties
  set ilmb_v10 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_v10:3.0 ilmb_v10 ]
  set_property CONFIG.C_LMB_NUM_SLAVES {2} $ilmb_v10


  # Create instance: dlmb_bram_if_cntlr, and set properties
  set dlmb_bram_if_cntlr [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 dlmb_bram_if_cntlr ]
  set_property CONFIG.C_ECC {0} $dlmb_bram_if_cntlr


  # Create instance: ilmb_bram_if_cntlr, and set properties
  set ilmb_bram_if_cntlr [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 ilmb_bram_if_cntlr ]
  set_property CONFIG.C_ECC {0} $ilmb_bram_if_cntlr


  # Create instance: lmb_bram, and set properties
  set lmb_bram [ create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen:8.4 lmb_bram ]
  set_property -dict [list \
    CONFIG.Memory_Type {True_Dual_Port_RAM} \
    CONFIG.use_bram_block {BRAM_Controller} \
  ] $lmb_bram


  # Create instance: dlmb_bram_if_cntlr1, and set properties
  set dlmb_bram_if_cntlr1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 dlmb_bram_if_cntlr1 ]
  set_property CONFIG.C_ECC {0} $dlmb_bram_if_cntlr1


  # Create instance: ilmb_bram_if_cntlr1, and set properties
  set ilmb_bram_if_cntlr1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 ilmb_bram_if_cntlr1 ]
  set_property CONFIG.C_ECC {0} $ilmb_bram_if_cntlr1


  # Create instance: lmb_bram1, and set properties
  set lmb_bram1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen:8.4 lmb_bram1 ]
  set_property -dict [list \
    CONFIG.Memory_Type {True_Dual_Port_RAM} \
    CONFIG.use_bram_block {BRAM_Controller} \
  ] $lmb_bram1


  # Create interface connections
  connect_bd_intf_net -intf_net Conn [get_bd_intf_pins dlmb_v10/LMB_Sl_1] [get_bd_intf_pins dlmb_bram_if_cntlr1/SLMB]
  connect_bd_intf_net -intf_net Conn1 [get_bd_intf_pins ilmb_v10/LMB_Sl_1] [get_bd_intf_pins ilmb_bram_if_cntlr1/SLMB]
  connect_bd_intf_net -intf_net dlmb_bram_if_cntlr1_BRAM_PORT [get_bd_intf_pins lmb_bram1/BRAM_PORTA] [get_bd_intf_pins dlmb_bram_if_cntlr1/BRAM_PORT]
  connect_bd_intf_net -intf_net ilmb_bram_if_cntlr1_BRAM_PORT [get_bd_intf_pins lmb_bram1/BRAM_PORTB] [get_bd_intf_pins ilmb_bram_if_cntlr1/BRAM_PORT]
  connect_bd_intf_net -intf_net microblaze_riscv_0_dlmb [get_bd_intf_pins dlmb_v10/LMB_M] [get_bd_intf_pins DLMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_dlmb_bus [get_bd_intf_pins dlmb_v10/LMB_Sl_0] [get_bd_intf_pins dlmb_bram_if_cntlr/SLMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_dlmb_cntlr [get_bd_intf_pins dlmb_bram_if_cntlr/BRAM_PORT] [get_bd_intf_pins lmb_bram/BRAM_PORTA]
  connect_bd_intf_net -intf_net microblaze_riscv_0_ilmb [get_bd_intf_pins ilmb_v10/LMB_M] [get_bd_intf_pins ILMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_ilmb_bus [get_bd_intf_pins ilmb_v10/LMB_Sl_0] [get_bd_intf_pins ilmb_bram_if_cntlr/SLMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_ilmb_cntlr [get_bd_intf_pins ilmb_bram_if_cntlr/BRAM_PORT] [get_bd_intf_pins lmb_bram/BRAM_PORTB]

  # Create port connections
  connect_bd_net -net SYS_Rst_1  [get_bd_pins SYS_Rst] \
  [get_bd_pins dlmb_v10/SYS_Rst] \
  [get_bd_pins dlmb_bram_if_cntlr/LMB_Rst] \
  [get_bd_pins ilmb_v10/SYS_Rst] \
  [get_bd_pins ilmb_bram_if_cntlr/LMB_Rst] \
  [get_bd_pins ilmb_bram_if_cntlr1/LMB_Rst] \
  [get_bd_pins dlmb_bram_if_cntlr1/LMB_Rst]
  connect_bd_net -net microblaze_riscv_0_Clk  [get_bd_pins LMB_Clk] \
  [get_bd_pins dlmb_v10/LMB_Clk] \
  [get_bd_pins dlmb_bram_if_cntlr/LMB_Clk] \
  [get_bd_pins ilmb_v10/LMB_Clk] \
  [get_bd_pins ilmb_bram_if_cntlr/LMB_Clk] \
  [get_bd_pins dlmb_bram_if_cntlr1/LMB_Clk] \
  [get_bd_pins ilmb_bram_if_cntlr1/LMB_Clk]

  # Restore current instance
  current_bd_instance $oldCurInst
}


# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports
  set click1_spi [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:spi_rtl:1.0 click1_spi ]

  set click2_spi [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:spi_rtl:1.0 click2_spi ]

  set led0 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 led0 ]

  set led1 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 led1 ]

  set led2 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 led2 ]

  set led4 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 led4 ]

  set scu35_uartc [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 scu35_uartc ]

  set sys_diff_clock [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 sys_diff_clock ]
  set_property -dict [ list \
   CONFIG.FREQ_HZ {100000000} \
   ] $sys_diff_clock

  set led3 [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 led3 ]

  set push_buttons [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 push_buttons ]

  set scu35_uartb [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:uart_rtl:1.0 scu35_uartb ]

  set iic_acl_main [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:iic_rtl:1.0 iic_acl_main ]

  set iic_eeprom_main [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:iic_rtl:1.0 iic_eeprom_main ]

  set iic_hsio_main [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:iic_rtl:1.0 iic_hsio_main ]

  set iic_ina_main [ create_bd_intf_port -mode Master -vlnv xilinx.com:interface:iic_rtl:1.0 iic_ina_main ]


  # Create ports
  set PMOD0_P1 [ create_bd_port -dir IO PMOD0_P1 ]
  set PMOD0_P2 [ create_bd_port -dir IO PMOD0_P2 ]
  set PMOD0_P3 [ create_bd_port -dir IO PMOD0_P3 ]
  set PMOD0_P4 [ create_bd_port -dir IO PMOD0_P4 ]
  set PMOD0_P5 [ create_bd_port -dir IO PMOD0_P5 ]
  set PMOD0_P6 [ create_bd_port -dir IO PMOD0_P6 ]
  set PMOD0_P7 [ create_bd_port -dir IO PMOD0_P7 ]
  set PMOD0_P8 [ create_bd_port -dir IO PMOD0_P8 ]
  set PMOD1_P1 [ create_bd_port -dir IO PMOD1_P1 ]
  set PMOD1_P2 [ create_bd_port -dir IO PMOD1_P2 ]
  set PMOD1_P3 [ create_bd_port -dir IO PMOD1_P3 ]
  set PMOD1_P4 [ create_bd_port -dir IO PMOD1_P4 ]
  set PMOD1_P5 [ create_bd_port -dir IO PMOD1_P5 ]
  set PMOD1_P6 [ create_bd_port -dir IO PMOD1_P6 ]
  set PMOD1_P7 [ create_bd_port -dir IO PMOD1_P7 ]
  set PMOD1_P8 [ create_bd_port -dir IO PMOD1_P8 ]
  set PMOD2_P1 [ create_bd_port -dir IO PMOD2_P1 ]
  set PMOD2_P2 [ create_bd_port -dir IO PMOD2_P2 ]
  set PMOD2_P3 [ create_bd_port -dir IO PMOD2_P3 ]
  set PMOD2_P4 [ create_bd_port -dir IO PMOD2_P4 ]
  set PMOD2_P5 [ create_bd_port -dir IO PMOD2_P5 ]
  set PMOD2_P6 [ create_bd_port -dir IO PMOD2_P6 ]
  set PMOD2_P7 [ create_bd_port -dir IO PMOD2_P7 ]
  set PMOD2_P8 [ create_bd_port -dir IO PMOD2_P8 ]
  set PMOD3_P1 [ create_bd_port -dir IO PMOD3_P1 ]
  set PMOD3_P2 [ create_bd_port -dir IO PMOD3_P2 ]
  set PMOD3_P3 [ create_bd_port -dir IO PMOD3_P3 ]
  set PMOD3_P4 [ create_bd_port -dir IO PMOD3_P4 ]
  set PMOD3_P5 [ create_bd_port -dir IO PMOD3_P5 ]
  set PMOD3_P6 [ create_bd_port -dir IO PMOD3_P6 ]
  set PMOD3_P7 [ create_bd_port -dir IO PMOD3_P7 ]
  set PMOD3_P8 [ create_bd_port -dir IO PMOD3_P8 ]
  set ACL_SCU35_INT1 [ create_bd_port -dir I ACL_SCU35_INT1 ]
  set ACL_SCU35_INT2 [ create_bd_port -dir I ACL_SCU35_INT2 ]
  set CLICK1_INT [ create_bd_port -dir I CLICK1_INT ]
  set CLICK1_RST [ create_bd_port -dir O -from 0 -to 0 CLICK1_RST ]
  set MCLICK1_3V3_ON [ create_bd_port -dir O -from 0 -to 0 MCLICK1_3V3_ON ]
  set CLICK2_RST [ create_bd_port -dir O -from 0 -to 0 CLICK2_RST ]
  set CLICK2_INT [ create_bd_port -dir I CLICK2_INT ]
  set MCLICK2_3V3_ON [ create_bd_port -dir O -from 0 -to 0 MCLICK2_3V3_ON ]
  set reset [ create_bd_port -dir I -type rst reset ]
  set_property -dict [ list \
   CONFIG.POLARITY {ACTIVE_LOW} \
 ] $reset

  # Create instance: microblaze_riscv_0, and set properties
  set microblaze_riscv_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:microblaze_riscv:1.0 microblaze_riscv_0 ]
  set_property -dict [list \
    CONFIG.C_DEBUG_ENABLED {1} \
    CONFIG.C_D_AXI {1} \
    CONFIG.C_D_LMB {1} \
    CONFIG.C_I_LMB {1} \
    CONFIG.C_OPTIMIZATION {2} \
    CONFIG.C_USE_COMPRESSION {1} \
    CONFIG.C_USE_MULDIV {2} \
  ] $microblaze_riscv_0


  # Create instance: microblaze_riscv_0_local_memory
  create_hier_cell_microblaze_riscv_0_local_memory [current_bd_instance .] microblaze_riscv_0_local_memory

  # Create instance: microblaze_riscv_0_axi_periph, and set properties
  set microblaze_riscv_0_axi_periph [ create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 microblaze_riscv_0_axi_periph ]
  set_property -dict [list \
    CONFIG.NUM_MI {19} \
    CONFIG.NUM_SI {1} \
  ] $microblaze_riscv_0_axi_periph


  # Create instance: microblaze_riscv_0_axi_intc, and set properties
  set microblaze_riscv_0_axi_intc [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_intc:4.1 microblaze_riscv_0_axi_intc ]
  set_property CONFIG.C_HAS_FAST {0} $microblaze_riscv_0_axi_intc


  # Create instance: microblaze_riscv_0_ilconcat, and set properties
  set microblaze_riscv_0_ilconcat [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconcat:1.0 microblaze_riscv_0_ilconcat ]
  set_property CONFIG.NUM_PORTS {18} $microblaze_riscv_0_ilconcat


  # Create instance: mdm_1, and set properties
  set mdm_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:mdm_riscv:1.0 mdm_1 ]

  # Create instance: clk_wiz_1, and set properties
  set clk_wiz_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_1 ]
  set_property -dict [list \
    CONFIG.CLKOUT1_JITTER {117.993} \
    CONFIG.CLKOUT1_PHASE_ERROR {105.461} \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {225} \
    CONFIG.CLKOUT2_JITTER {137.681} \
    CONFIG.CLKOUT2_PHASE_ERROR {105.461} \
    CONFIG.CLKOUT2_USED {true} \
    CONFIG.CLK_IN1_BOARD_INTERFACE {sys_diff_clock} \
    CONFIG.MMCM_CLKFBOUT_MULT_F {9.000} \
    CONFIG.MMCM_CLKOUT0_DIVIDE_F {4.000} \
    CONFIG.MMCM_CLKOUT1_DIVIDE {9} \
    CONFIG.MMCM_DIVCLK_DIVIDE {1} \
    CONFIG.NUM_OUT_CLKS {2} \
    CONFIG.PRIM_SOURCE {Differential_clock_capable_pin} \
    CONFIG.RESET_BOARD_INTERFACE {reset} \
    CONFIG.RESET_PORT {resetn} \
    CONFIG.RESET_TYPE {ACTIVE_LOW} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $clk_wiz_1


  # Create instance: rst_clk_wiz_1_100M, and set properties
  set rst_clk_wiz_1_100M [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_clk_wiz_1_100M ]

  # Create instance: axi_timer_0, and set properties
  set axi_timer_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_timer:2.0 axi_timer_0 ]

  # Create instance: axi_uartlite_0, and set properties
  set axi_uartlite_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite:2.0 axi_uartlite_0 ]
  set_property -dict [list \
    CONFIG.C_BAUDRATE {115200} \
    CONFIG.C_S_AXI_ACLK_FREQ_HZ {225000000} \
    CONFIG.UARTLITE_BOARD_INTERFACE {scu35_uartb} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_uartlite_0


  # Create instance: axi_uartlite_1, and set properties
  set axi_uartlite_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_uartlite:2.0 axi_uartlite_1 ]
  set_property -dict [list \
    CONFIG.C_BAUDRATE {115200} \
    CONFIG.C_S_AXI_ACLK_FREQ_HZ {225000000} \
    CONFIG.UARTLITE_BOARD_INTERFACE {scu35_uartc} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_uartlite_1


  # Create instance: axi_gpio_0, and set properties
  set axi_gpio_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_0 ]
  set_property -dict [list \
    CONFIG.C_ALL_OUTPUTS {0} \
    CONFIG.C_GPIO_WIDTH {8} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
    CONFIG.C_IS_DUAL {0} \
  ] $axi_gpio_0


  # Create instance: fanout_pmod_0, and set properties
  set block_name fanout_pmod
  set block_cell_name fanout_pmod_0
  if { [catch {set fanout_pmod_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $fanout_pmod_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: fanout_pmod_1, and set properties
  set block_name fanout_pmod
  set block_cell_name fanout_pmod_1
  if { [catch {set fanout_pmod_1 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $fanout_pmod_1 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: axi_gpio_1, and set properties
  set axi_gpio_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_1 ]
  set_property -dict [list \
    CONFIG.C_ALL_OUTPUTS {0} \
    CONFIG.C_GPIO_WIDTH {8} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
  ] $axi_gpio_1


  # Create instance: axi_gpio_2, and set properties
  set axi_gpio_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_2 ]
  set_property -dict [list \
    CONFIG.C_GPIO_WIDTH {8} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
  ] $axi_gpio_2


  # Create instance: axi_gpio_3, and set properties
  set axi_gpio_3 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_3 ]
  set_property -dict [list \
    CONFIG.C_GPIO_WIDTH {8} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
  ] $axi_gpio_3


  # Create instance: axi_gpio_4, and set properties
  set axi_gpio_4 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_4 ]
  set_property -dict [list \
    CONFIG.C_INTERRUPT_PRESENT {1} \
    CONFIG.GPIO2_BOARD_INTERFACE {led1} \
    CONFIG.GPIO_BOARD_INTERFACE {led0} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_gpio_4


  # Create instance: fanout_pmod_2, and set properties
  set block_name fanout_pmod
  set block_cell_name fanout_pmod_2
  if { [catch {set fanout_pmod_2 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $fanout_pmod_2 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: fanout_pmod_3, and set properties
  set block_name fanout_pmod
  set block_cell_name fanout_pmod_3
  if { [catch {set fanout_pmod_3 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $fanout_pmod_3 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: axi_iic_0, and set properties
  set axi_iic_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_0 ]
  set_property -dict [list \
    CONFIG.IIC_BOARD_INTERFACE {iic_acl_main} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_iic_0


  # Create instance: axi_iic_1, and set properties
  set axi_iic_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_1 ]
  set_property -dict [list \
    CONFIG.IIC_BOARD_INTERFACE {iic_eeprom_main} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_iic_1


  # Create instance: axi_quad_spi_0, and set properties
  set axi_quad_spi_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_quad_spi:3.2 axi_quad_spi_0 ]
  set_property -dict [list \
    CONFIG.C_USE_STARTUP {1} \
    CONFIG.C_USE_STARTUP_INT {1} \
  ] $axi_quad_spi_0


  # Create instance: axi_iic_2, and set properties
  set axi_iic_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_2 ]
  set_property -dict [list \
    CONFIG.IIC_BOARD_INTERFACE {iic_hsio_main} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_iic_2


  # Create instance: axi_iic_3, and set properties
  set axi_iic_3 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_iic:2.1 axi_iic_3 ]
  set_property -dict [list \
    CONFIG.IIC_BOARD_INTERFACE {iic_ina_main} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_iic_3


  # Create instance: pull_high, and set properties
  set pull_high [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconstant:1.0 pull_high ]

  # Create instance: axi_quad_spi_1, and set properties
  set axi_quad_spi_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_quad_spi:3.2 axi_quad_spi_1 ]

  # Create instance: axi_gpio_7, and set properties
  set axi_gpio_7 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_7 ]
  set_property -dict [list \
    CONFIG.C_ALL_INPUTS {1} \
    CONFIG.C_GPIO_WIDTH {2} \
    CONFIG.C_INTERRUPT_PRESENT {1} \
  ] $axi_gpio_7


  # Create instance: axi_quad_spi_2, and set properties
  set axi_quad_spi_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_quad_spi:3.2 axi_quad_spi_2 ]

  # Create instance: ilconcat_0, and set properties
  set ilconcat_0 [ create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconcat:1.0 ilconcat_0 ]

  # Create instance: axi_gpio_5, and set properties
  set axi_gpio_5 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_5 ]
  set_property -dict [list \
    CONFIG.C_INTERRUPT_PRESENT {1} \
    CONFIG.GPIO2_BOARD_INTERFACE {led3} \
    CONFIG.GPIO_BOARD_INTERFACE {led2} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_gpio_5


  # Create instance: axi_gpio_6, and set properties
  set axi_gpio_6 [ create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio:2.0 axi_gpio_6 ]
  set_property -dict [list \
    CONFIG.C_INTERRUPT_PRESENT {1} \
    CONFIG.GPIO2_BOARD_INTERFACE {push_buttons} \
    CONFIG.GPIO_BOARD_INTERFACE {led4} \
    CONFIG.USE_BOARD_FLOW {true} \
  ] $axi_gpio_6


  # Create interface connections
  connect_bd_intf_net -intf_net axi_gpio_4_GPIO [get_bd_intf_ports led0] [get_bd_intf_pins axi_gpio_4/GPIO]
  connect_bd_intf_net -intf_net axi_gpio_4_GPIO2 [get_bd_intf_ports led1] [get_bd_intf_pins axi_gpio_4/GPIO2]
  connect_bd_intf_net -intf_net axi_gpio_5_GPIO [get_bd_intf_ports led2] [get_bd_intf_pins axi_gpio_5/GPIO]
  connect_bd_intf_net -intf_net axi_gpio_5_GPIO2 [get_bd_intf_ports led3] [get_bd_intf_pins axi_gpio_5/GPIO2]
  connect_bd_intf_net -intf_net axi_gpio_6_GPIO [get_bd_intf_ports led4] [get_bd_intf_pins axi_gpio_6/GPIO]
  connect_bd_intf_net -intf_net axi_gpio_6_GPIO2 [get_bd_intf_ports push_buttons] [get_bd_intf_pins axi_gpio_6/GPIO2]
  connect_bd_intf_net -intf_net axi_iic_0_IIC [get_bd_intf_ports iic_acl_main] [get_bd_intf_pins axi_iic_0/IIC]
  connect_bd_intf_net -intf_net axi_iic_1_IIC [get_bd_intf_ports iic_eeprom_main] [get_bd_intf_pins axi_iic_1/IIC]
  connect_bd_intf_net -intf_net axi_iic_2_IIC [get_bd_intf_ports iic_hsio_main] [get_bd_intf_pins axi_iic_2/IIC]
  connect_bd_intf_net -intf_net axi_iic_3_IIC [get_bd_intf_ports iic_ina_main] [get_bd_intf_pins axi_iic_3/IIC]
  connect_bd_intf_net -intf_net axi_quad_spi_1_SPI_0 [get_bd_intf_ports click1_spi] [get_bd_intf_pins axi_quad_spi_1/SPI_0]
  connect_bd_intf_net -intf_net axi_quad_spi_2_SPI_0 [get_bd_intf_ports click2_spi] [get_bd_intf_pins axi_quad_spi_2/SPI_0]
  connect_bd_intf_net -intf_net axi_uartlite_0_UART [get_bd_intf_ports scu35_uartb] [get_bd_intf_pins axi_uartlite_0/UART]
  connect_bd_intf_net -intf_net axi_uartlite_1_UART [get_bd_intf_ports scu35_uartc] [get_bd_intf_pins axi_uartlite_1/UART]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_dp [get_bd_intf_pins microblaze_riscv_0_axi_periph/S00_AXI] [get_bd_intf_pins microblaze_riscv_0/M_AXI_DP]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M01_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M01_AXI] [get_bd_intf_pins axi_timer_0/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M02_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M02_AXI] [get_bd_intf_pins axi_uartlite_0/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M03_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M03_AXI] [get_bd_intf_pins axi_gpio_0/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M04_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M04_AXI] [get_bd_intf_pins axi_gpio_1/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M05_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M05_AXI] [get_bd_intf_pins axi_gpio_2/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M06_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M06_AXI] [get_bd_intf_pins axi_gpio_3/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M07_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M07_AXI] [get_bd_intf_pins axi_gpio_4/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M08_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M08_AXI] [get_bd_intf_pins axi_iic_0/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M09_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M09_AXI] [get_bd_intf_pins axi_iic_1/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M10_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M10_AXI] [get_bd_intf_pins axi_quad_spi_0/AXI_LITE]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M11_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M11_AXI] [get_bd_intf_pins axi_iic_2/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M12_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M12_AXI] [get_bd_intf_pins axi_iic_3/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M13_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M13_AXI] [get_bd_intf_pins axi_quad_spi_1/AXI_LITE]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M14_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M14_AXI] [get_bd_intf_pins axi_gpio_7/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M15_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M15_AXI] [get_bd_intf_pins axi_quad_spi_2/AXI_LITE]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M16_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M16_AXI] [get_bd_intf_pins axi_uartlite_1/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M17_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M17_AXI] [get_bd_intf_pins axi_gpio_5/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_axi_periph_M18_AXI [get_bd_intf_pins microblaze_riscv_0_axi_periph/M18_AXI] [get_bd_intf_pins axi_gpio_6/S_AXI]
  connect_bd_intf_net -intf_net microblaze_riscv_0_debug [get_bd_intf_pins mdm_1/MBDEBUG_0] [get_bd_intf_pins microblaze_riscv_0/DEBUG]
  connect_bd_intf_net -intf_net microblaze_riscv_0_dlmb_1 [get_bd_intf_pins microblaze_riscv_0/DLMB] [get_bd_intf_pins microblaze_riscv_0_local_memory/DLMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_ilmb_1 [get_bd_intf_pins microblaze_riscv_0/ILMB] [get_bd_intf_pins microblaze_riscv_0_local_memory/ILMB]
  connect_bd_intf_net -intf_net microblaze_riscv_0_intc_axi [get_bd_intf_pins microblaze_riscv_0_axi_periph/M00_AXI] [get_bd_intf_pins microblaze_riscv_0_axi_intc/s_axi]
  connect_bd_intf_net -intf_net microblaze_riscv_0_interrupt [get_bd_intf_pins microblaze_riscv_0_axi_intc/interrupt] [get_bd_intf_pins microblaze_riscv_0/INTERRUPT]
  connect_bd_intf_net -intf_net sys_diff_clock_1 [get_bd_intf_ports sys_diff_clock] [get_bd_intf_pins clk_wiz_1/CLK_IN1_D]

  # Create port connections
  connect_bd_net -net ACL_SCU35_INT1_1  [get_bd_ports ACL_SCU35_INT1] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In12]
  connect_bd_net -net ACL_SCU35_INT2_1  [get_bd_ports ACL_SCU35_INT2] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In13]
  connect_bd_net -net CLICK1_INT_1  [get_bd_ports CLICK1_INT] \
  [get_bd_pins ilconcat_0/In0]
  connect_bd_net -net CLICK2_INT_1  [get_bd_ports CLICK2_INT] \
  [get_bd_pins ilconcat_0/In1]
  connect_bd_net -net Net  [get_bd_ports PMOD0_P1] \
  [get_bd_pins fanout_pmod_0/pin01]
  connect_bd_net -net Net1  [get_bd_ports PMOD0_P2] \
  [get_bd_pins fanout_pmod_0/pin02]
  connect_bd_net -net Net2  [get_bd_ports PMOD0_P3] \
  [get_bd_pins fanout_pmod_0/pin03]
  connect_bd_net -net Net3  [get_bd_ports PMOD0_P4] \
  [get_bd_pins fanout_pmod_0/pin04]
  connect_bd_net -net Net4  [get_bd_ports PMOD0_P5] \
  [get_bd_pins fanout_pmod_0/pin05]
  connect_bd_net -net Net5  [get_bd_ports PMOD0_P6] \
  [get_bd_pins fanout_pmod_0/pin06]
  connect_bd_net -net Net6  [get_bd_ports PMOD0_P7] \
  [get_bd_pins fanout_pmod_0/pin07]
  connect_bd_net -net Net7  [get_bd_ports PMOD0_P8] \
  [get_bd_pins fanout_pmod_0/pin08]
  connect_bd_net -net Net8  [get_bd_ports PMOD1_P8] \
  [get_bd_pins fanout_pmod_1/pin08]
  connect_bd_net -net Net9  [get_bd_ports PMOD1_P7] \
  [get_bd_pins fanout_pmod_1/pin07]
  connect_bd_net -net Net10  [get_bd_ports PMOD1_P6] \
  [get_bd_pins fanout_pmod_1/pin06]
  connect_bd_net -net Net11  [get_bd_ports PMOD1_P5] \
  [get_bd_pins fanout_pmod_1/pin05]
  connect_bd_net -net Net12  [get_bd_ports PMOD1_P4] \
  [get_bd_pins fanout_pmod_1/pin04]
  connect_bd_net -net Net13  [get_bd_ports PMOD1_P3] \
  [get_bd_pins fanout_pmod_1/pin03]
  connect_bd_net -net Net14  [get_bd_ports PMOD1_P2] \
  [get_bd_pins fanout_pmod_1/pin02]
  connect_bd_net -net Net15  [get_bd_ports PMOD1_P1] \
  [get_bd_pins fanout_pmod_1/pin01]
  connect_bd_net -net Net16  [get_bd_ports PMOD2_P1] \
  [get_bd_pins fanout_pmod_2/pin01]
  connect_bd_net -net Net17  [get_bd_ports PMOD2_P2] \
  [get_bd_pins fanout_pmod_2/pin02]
  connect_bd_net -net Net18  [get_bd_ports PMOD2_P3] \
  [get_bd_pins fanout_pmod_2/pin03]
  connect_bd_net -net Net19  [get_bd_ports PMOD2_P4] \
  [get_bd_pins fanout_pmod_2/pin04]
  connect_bd_net -net Net20  [get_bd_ports PMOD2_P5] \
  [get_bd_pins fanout_pmod_2/pin05]
  connect_bd_net -net Net21  [get_bd_ports PMOD2_P6] \
  [get_bd_pins fanout_pmod_2/pin06]
  connect_bd_net -net Net22  [get_bd_ports PMOD2_P7] \
  [get_bd_pins fanout_pmod_2/pin07]
  connect_bd_net -net Net23  [get_bd_ports PMOD2_P8] \
  [get_bd_pins fanout_pmod_2/pin08]
  connect_bd_net -net Net24  [get_bd_ports PMOD3_P1] \
  [get_bd_pins fanout_pmod_3/pin01]
  connect_bd_net -net Net25  [get_bd_ports PMOD3_P2] \
  [get_bd_pins fanout_pmod_3/pin02]
  connect_bd_net -net Net26  [get_bd_ports PMOD3_P3] \
  [get_bd_pins fanout_pmod_3/pin03]
  connect_bd_net -net Net27  [get_bd_ports PMOD3_P4] \
  [get_bd_pins fanout_pmod_3/pin04]
  connect_bd_net -net Net28  [get_bd_ports PMOD3_P5] \
  [get_bd_pins fanout_pmod_3/pin05]
  connect_bd_net -net Net29  [get_bd_ports PMOD3_P6] \
  [get_bd_pins fanout_pmod_3/pin06]
  connect_bd_net -net Net30  [get_bd_ports PMOD3_P7] \
  [get_bd_pins fanout_pmod_3/pin07]
  connect_bd_net -net Net31  [get_bd_ports PMOD3_P8] \
  [get_bd_pins fanout_pmod_3/pin08]
  connect_bd_net -net axi_gpio_0_gpio_io_o  [get_bd_pins axi_gpio_0/gpio_io_o] \
  [get_bd_pins fanout_pmod_0/pmod_i]
  connect_bd_net -net axi_gpio_0_gpio_io_t  [get_bd_pins axi_gpio_0/gpio_io_t] \
  [get_bd_pins fanout_pmod_0/pmod_t]
  connect_bd_net -net axi_gpio_0_ip2intc_irpt  [get_bd_pins axi_gpio_0/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In6]
  connect_bd_net -net axi_gpio_1_gpio_io_o  [get_bd_pins axi_gpio_1/gpio_io_o] \
  [get_bd_pins fanout_pmod_1/pmod_i]
  connect_bd_net -net axi_gpio_1_gpio_io_t  [get_bd_pins axi_gpio_1/gpio_io_t] \
  [get_bd_pins fanout_pmod_1/pmod_t]
  connect_bd_net -net axi_gpio_1_ip2intc_irpt  [get_bd_pins axi_gpio_1/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In7]
  connect_bd_net -net axi_gpio_2_gpio_io_o  [get_bd_pins axi_gpio_2/gpio_io_o] \
  [get_bd_pins fanout_pmod_2/pmod_i]
  connect_bd_net -net axi_gpio_2_gpio_io_t  [get_bd_pins axi_gpio_2/gpio_io_t] \
  [get_bd_pins fanout_pmod_2/pmod_t]
  connect_bd_net -net axi_gpio_2_ip2intc_irpt  [get_bd_pins axi_gpio_2/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In8]
  connect_bd_net -net axi_gpio_3_gpio_io_o  [get_bd_pins axi_gpio_3/gpio_io_o] \
  [get_bd_pins fanout_pmod_3/pmod_i]
  connect_bd_net -net axi_gpio_3_gpio_io_t  [get_bd_pins axi_gpio_3/gpio_io_t] \
  [get_bd_pins fanout_pmod_3/pmod_t]
  connect_bd_net -net axi_gpio_3_ip2intc_irpt  [get_bd_pins axi_gpio_3/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In9]
  connect_bd_net -net axi_gpio_4_ip2intc_irpt  [get_bd_pins axi_gpio_4/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In10]
  connect_bd_net -net axi_gpio_5_ip2intc_irpt  [get_bd_pins axi_gpio_7/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In14]
  connect_bd_net -net axi_iic_0_iic2intc_irpt  [get_bd_pins axi_iic_0/iic2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In2]
  connect_bd_net -net axi_iic_1_iic2intc_irpt  [get_bd_pins axi_iic_1/iic2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In3]
  connect_bd_net -net axi_iic_2_iic2intc_irpt  [get_bd_pins axi_iic_2/iic2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In4]
  connect_bd_net -net axi_iic_3_iic2intc_irpt  [get_bd_pins axi_iic_3/iic2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In5]
  connect_bd_net -net axi_quad_spi_0_ip2intc_irpt  [get_bd_pins axi_quad_spi_0/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In11]
  connect_bd_net -net axi_quad_spi_1_ip2intc_irpt  [get_bd_pins axi_quad_spi_1/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In15]
  connect_bd_net -net axi_quad_spi_2_ip2intc_irpt  [get_bd_pins axi_quad_spi_2/ip2intc_irpt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In16]
  connect_bd_net -net axi_timer_0_interrupt  [get_bd_pins axi_timer_0/interrupt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In0]
  connect_bd_net -net axi_uartlite_0_interrupt  [get_bd_pins axi_uartlite_0/interrupt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In1]
  connect_bd_net -net axi_uartlite_1_interrupt  [get_bd_pins axi_uartlite_1/interrupt] \
  [get_bd_pins microblaze_riscv_0_ilconcat/In17]
  connect_bd_net -net clk_wiz_1_clk_out2  [get_bd_pins clk_wiz_1/clk_out2] \
  [get_bd_pins axi_quad_spi_0/ext_spi_clk] \
  [get_bd_pins axi_quad_spi_1/ext_spi_clk] \
  [get_bd_pins axi_quad_spi_2/ext_spi_clk]
  connect_bd_net -net clk_wiz_1_locked  [get_bd_pins clk_wiz_1/locked] \
  [get_bd_pins rst_clk_wiz_1_100M/dcm_locked]
  connect_bd_net -net fanout_pmod_0_pmod_o  [get_bd_pins fanout_pmod_0/pmod_o] \
  [get_bd_pins axi_gpio_0/gpio_io_i]
  connect_bd_net -net fanout_pmod_1_pmod_o  [get_bd_pins fanout_pmod_1/pmod_o] \
  [get_bd_pins axi_gpio_1/gpio_io_i]
  connect_bd_net -net fanout_pmod_2_pmod_o  [get_bd_pins fanout_pmod_2/pmod_o] \
  [get_bd_pins axi_gpio_2/gpio_io_i]
  connect_bd_net -net fanout_pmod_3_pmod_o  [get_bd_pins fanout_pmod_3/pmod_o] \
  [get_bd_pins axi_gpio_3/gpio_io_i]
  connect_bd_net -net ilconcat_0_dout  [get_bd_pins ilconcat_0/dout] \
  [get_bd_pins axi_gpio_7/gpio_io_i]
  connect_bd_net -net mdm_1_debug_sys_rst  [get_bd_pins mdm_1/Debug_SYS_Rst] \
  [get_bd_pins rst_clk_wiz_1_100M/mb_debug_sys_rst]
  connect_bd_net -net microblaze_riscv_0_Clk  [get_bd_pins clk_wiz_1/clk_out1] \
  [get_bd_pins microblaze_riscv_0/Clk] \
  [get_bd_pins microblaze_riscv_0_axi_intc/s_axi_aclk] \
  [get_bd_pins microblaze_riscv_0_local_memory/LMB_Clk] \
  [get_bd_pins axi_timer_0/s_axi_aclk] \
  [get_bd_pins axi_gpio_0/s_axi_aclk] \
  [get_bd_pins axi_gpio_1/s_axi_aclk] \
  [get_bd_pins axi_gpio_2/s_axi_aclk] \
  [get_bd_pins axi_gpio_3/s_axi_aclk] \
  [get_bd_pins axi_gpio_4/s_axi_aclk] \
  [get_bd_pins axi_gpio_7/s_axi_aclk] \
  [get_bd_pins axi_iic_0/s_axi_aclk] \
  [get_bd_pins axi_iic_1/s_axi_aclk] \
  [get_bd_pins axi_iic_2/s_axi_aclk] \
  [get_bd_pins axi_iic_3/s_axi_aclk] \
  [get_bd_pins axi_quad_spi_0/s_axi_aclk] \
  [get_bd_pins axi_quad_spi_1/s_axi_aclk] \
  [get_bd_pins axi_quad_spi_2/s_axi_aclk] \
  [get_bd_pins axi_uartlite_0/s_axi_aclk] \
  [get_bd_pins axi_uartlite_1/s_axi_aclk] \
  [get_bd_pins microblaze_riscv_0_axi_periph/aclk] \
  [get_bd_pins rst_clk_wiz_1_100M/slowest_sync_clk] \
  [get_bd_pins axi_gpio_5/s_axi_aclk] \
  [get_bd_pins axi_gpio_6/s_axi_aclk]
  connect_bd_net -net microblaze_riscv_0_intr  [get_bd_pins microblaze_riscv_0_ilconcat/dout] \
  [get_bd_pins microblaze_riscv_0_axi_intc/intr]
  connect_bd_net -net pull_high_dout  [get_bd_pins pull_high/dout] \
  [get_bd_ports MCLICK1_3V3_ON] \
  [get_bd_ports MCLICK2_3V3_ON]
  connect_bd_net -net reset_1  [get_bd_ports reset] \
  [get_bd_pins clk_wiz_1/resetn] \
  [get_bd_pins rst_clk_wiz_1_100M/ext_reset_in]
  connect_bd_net -net rst_clk_wiz_1_100M_bus_struct_reset  [get_bd_pins rst_clk_wiz_1_100M/bus_struct_reset] \
  [get_bd_pins microblaze_riscv_0_local_memory/SYS_Rst]
  connect_bd_net -net rst_clk_wiz_1_100M_mb_reset  [get_bd_pins rst_clk_wiz_1_100M/mb_reset] \
  [get_bd_pins microblaze_riscv_0/Reset]
  connect_bd_net -net rst_clk_wiz_1_100M_peripheral_aresetn  [get_bd_pins rst_clk_wiz_1_100M/peripheral_aresetn] \
  [get_bd_pins microblaze_riscv_0_axi_intc/s_axi_aresetn] \
  [get_bd_pins axi_timer_0/s_axi_aresetn] \
  [get_bd_ports CLICK1_RST] \
  [get_bd_ports CLICK2_RST] \
  [get_bd_pins axi_gpio_0/s_axi_aresetn] \
  [get_bd_pins axi_gpio_1/s_axi_aresetn] \
  [get_bd_pins axi_gpio_2/s_axi_aresetn] \
  [get_bd_pins axi_gpio_3/s_axi_aresetn] \
  [get_bd_pins axi_gpio_4/s_axi_aresetn] \
  [get_bd_pins axi_gpio_7/s_axi_aresetn] \
  [get_bd_pins axi_iic_0/s_axi_aresetn] \
  [get_bd_pins axi_iic_1/s_axi_aresetn] \
  [get_bd_pins axi_iic_2/s_axi_aresetn] \
  [get_bd_pins axi_iic_3/s_axi_aresetn] \
  [get_bd_pins axi_quad_spi_0/s_axi_aresetn] \
  [get_bd_pins axi_quad_spi_1/s_axi_aresetn] \
  [get_bd_pins axi_quad_spi_2/s_axi_aresetn] \
  [get_bd_pins axi_uartlite_0/s_axi_aresetn] \
  [get_bd_pins axi_uartlite_1/s_axi_aresetn] \
  [get_bd_pins microblaze_riscv_0_axi_periph/aresetn] \
  [get_bd_pins axi_gpio_5/s_axi_aresetn] \
  [get_bd_pins axi_gpio_6/s_axi_aresetn]

  # Create address segments
  assign_bd_address -offset 0x40000000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_0/S_AXI/Reg] -force
  assign_bd_address -offset 0x40010000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_1/S_AXI/Reg] -force
  assign_bd_address -offset 0x40020000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_2/S_AXI/Reg] -force
  assign_bd_address -offset 0x40030000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_3/S_AXI/Reg] -force
  assign_bd_address -offset 0x40040000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_4/S_AXI/Reg] -force
  assign_bd_address -offset 0x40050000 -range 0x00010000 -with_name SEG_axi_gpio_5_Reg -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_7/S_AXI/Reg] -force
  assign_bd_address -offset 0x40060000 -range 0x00010000 -with_name SEG_axi_gpio_5_Reg_1 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_5/S_AXI/Reg] -force
  assign_bd_address -offset 0x40070000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_gpio_6/S_AXI/Reg] -force
  assign_bd_address -offset 0x40800000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_iic_0/S_AXI/Reg] -force
  assign_bd_address -offset 0x40810000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_iic_1/S_AXI/Reg] -force
  assign_bd_address -offset 0x40820000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_iic_2/S_AXI/Reg] -force
  assign_bd_address -offset 0x40830000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_iic_3/S_AXI/Reg] -force
  assign_bd_address -offset 0x44A00000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_quad_spi_0/AXI_LITE/Reg] -force
  assign_bd_address -offset 0x44A10000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_quad_spi_1/AXI_LITE/Reg] -force
  assign_bd_address -offset 0x44A20000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_quad_spi_2/AXI_LITE/Reg] -force
  assign_bd_address -offset 0x41C00000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_timer_0/S_AXI/Reg] -force
  assign_bd_address -offset 0x40600000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_uartlite_0/S_AXI/Reg] -force
  assign_bd_address -offset 0x40700000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs axi_uartlite_1/S_AXI/Reg] -force
  assign_bd_address -offset 0x00020000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs microblaze_riscv_0_local_memory/dlmb_bram_if_cntlr1/SLMB/Mem] -force
  assign_bd_address -offset 0x00000000 -range 0x00020000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs microblaze_riscv_0_local_memory/dlmb_bram_if_cntlr/SLMB/Mem] -force
  assign_bd_address -offset 0x41200000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Data] [get_bd_addr_segs microblaze_riscv_0_axi_intc/S_AXI/Reg] -force
  assign_bd_address -offset 0x00020000 -range 0x00010000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Instruction] [get_bd_addr_segs microblaze_riscv_0_local_memory/ilmb_bram_if_cntlr1/SLMB/Mem] -force
  assign_bd_address -offset 0x00000000 -range 0x00020000 -target_address_space [get_bd_addr_spaces microblaze_riscv_0/Instruction] [get_bd_addr_segs microblaze_riscv_0_local_memory/ilmb_bram_if_cntlr/SLMB/Mem] -force


  # Restore current instance
  current_bd_instance $oldCurInst

  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


common::send_gid_msg -ssname BD::TCL -id 2053 -severity "WARNING" "This Tcl script was generated from a block design that has not been validated. It is possible that design <$design_name> may result in errors during validation."

