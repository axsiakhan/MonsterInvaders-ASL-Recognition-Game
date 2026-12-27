## basys3.xdc - pins for game_top_v1 / game_top_v2 (same ports for both)
## Add this ONE file under Constraints in Vivado.

## 100 MHz clock
set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Buttons: btnU = reset, btnC = start
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports btnU]
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports btnC]
set_property -dict { PACKAGE_PIN U17 IOSTANDARD LVCMOS33 } [get_ports btnD]

## Switches
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {sw[0]}]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports {sw[1]}]
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS33 } [get_ports {sw[2]}]
set_property -dict { PACKAGE_PIN W17 IOSTANDARD LVCMOS33 } [get_ports {sw[3]}]
set_property -dict { PACKAGE_PIN W15 IOSTANDARD LVCMOS33 } [get_ports {sw[4]}]
set_property -dict { PACKAGE_PIN V15 IOSTANDARD LVCMOS33 } [get_ports {sw[5]}]
set_property -dict { PACKAGE_PIN W14 IOSTANDARD LVCMOS33 } [get_ports {sw[6]}]
set_property -dict { PACKAGE_PIN W13 IOSTANDARD LVCMOS33 } [get_ports {sw[7]}]
set_property -dict { PACKAGE_PIN V2 IOSTANDARD LVCMOS33 } [get_ports {sw[8]}]
set_property -dict { PACKAGE_PIN T3 IOSTANDARD LVCMOS33 } [get_ports {sw[9]}]
set_property -dict { PACKAGE_PIN T2 IOSTANDARD LVCMOS33 } [get_ports {sw[10]}]
set_property -dict { PACKAGE_PIN R3 IOSTANDARD LVCMOS33 } [get_ports {sw[11]}]
set_property -dict { PACKAGE_PIN W2 IOSTANDARD LVCMOS33 } [get_ports {sw[12]}]
set_property -dict { PACKAGE_PIN U1 IOSTANDARD LVCMOS33 } [get_ports {sw[13]}]
set_property -dict { PACKAGE_PIN T1 IOSTANDARD LVCMOS33 } [get_ports {sw[14]}]
set_property -dict { PACKAGE_PIN R2 IOSTANDARD LVCMOS33 } [get_ports {sw[15]}]

## LEDs
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN V19 IOSTANDARD LVCMOS33 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN W18 IOSTANDARD LVCMOS33 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN U15 IOSTANDARD LVCMOS33 } [get_ports {led[5]}]
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports {led[6]}]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports {led[7]}]
set_property -dict { PACKAGE_PIN V13 IOSTANDARD LVCMOS33 } [get_ports {led[8]}]
set_property -dict { PACKAGE_PIN V3 IOSTANDARD LVCMOS33 } [get_ports {led[9]}]
set_property -dict { PACKAGE_PIN W3 IOSTANDARD LVCMOS33 } [get_ports {led[10]}]
set_property -dict { PACKAGE_PIN U3 IOSTANDARD LVCMOS33 } [get_ports {led[11]}]
set_property -dict { PACKAGE_PIN P3 IOSTANDARD LVCMOS33 } [get_ports {led[12]}]
set_property -dict { PACKAGE_PIN N3 IOSTANDARD LVCMOS33 } [get_ports {led[13]}]
set_property -dict { PACKAGE_PIN P1 IOSTANDARD LVCMOS33 } [get_ports {led[14]}]
set_property -dict { PACKAGE_PIN L1 IOSTANDARD LVCMOS33 } [get_ports {led[15]}]

## 7-segment: seg[0]=a ... seg[6]=g; an[0] = right-most digit
set_property -dict { PACKAGE_PIN W7 IOSTANDARD LVCMOS33 } [get_ports {seg[0]}]
set_property -dict { PACKAGE_PIN W6 IOSTANDARD LVCMOS33 } [get_ports {seg[1]}]
set_property -dict { PACKAGE_PIN U8 IOSTANDARD LVCMOS33 } [get_ports {seg[2]}]
set_property -dict { PACKAGE_PIN V8 IOSTANDARD LVCMOS33 } [get_ports {seg[3]}]
set_property -dict { PACKAGE_PIN U5 IOSTANDARD LVCMOS33 } [get_ports {seg[4]}]
set_property -dict { PACKAGE_PIN V5 IOSTANDARD LVCMOS33 } [get_ports {seg[5]}]
set_property -dict { PACKAGE_PIN U7 IOSTANDARD LVCMOS33 } [get_ports {seg[6]}]
set_property -dict { PACKAGE_PIN U2 IOSTANDARD LVCMOS33 } [get_ports {an[0]}]
set_property -dict { PACKAGE_PIN U4 IOSTANDARD LVCMOS33 } [get_ports {an[1]}]
set_property -dict { PACKAGE_PIN V4 IOSTANDARD LVCMOS33 } [get_ports {an[2]}]
set_property -dict { PACKAGE_PIN W4 IOSTANDARD LVCMOS33 } [get_ports {an[3]}]

## Copper pads on Pmod JA. ACTIVE-LOW: a pad touching its ground tape reads 0.
## The FPGA pull-up holds an untouched pad at 1, so NO external resistors are needed.
## pad_n[0] = TI    thumb-index tip    (JA1)
set_property -dict { PACKAGE_PIN A14 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[0]}]
## pad_n[1] = TM    thumb-middle tip   (JA2)
set_property -dict { PACKAGE_PIN A16 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[1]}]
## pad_n[2] = TR    thumb-ring tip     (JA3)
set_property -dict { PACKAGE_PIN B15 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[2]}]
## pad_n[3] = TP    thumb-pinky tip    (JA4)
set_property -dict { PACKAGE_PIN B16 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[3]}]
## pad_n[4] = IM    index-middle side  (JA7)
set_property -dict { PACKAGE_PIN A15 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[4]}]
## pad_n[5] = MP    middle-to-palm     (JA8)
set_property -dict { PACKAGE_PIN A17 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[5]}]
## pad_n[6] = TPalm thumb-to-palm      (JA9)
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[6]}]
## pad_n[7] = TC    thumb on curled    (JA10)
set_property -dict { PACKAGE_PIN C16 IOSTANDARD LVCMOS33 PULLTYPE PULLUP } [get_ports {pad_n[7]}]


## ---- 3 flex sensors on JXADC (see bottom of file) ----

## avoids the CFGBVS warning
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]


## =========================================
## VGA CONNECTOR - BASYS 3
## =========================================

## RED
set_property -dict { PACKAGE_PIN G19 IOSTANDARD LVCMOS33 } [get_ports {VGA_R[0]}]
set_property -dict { PACKAGE_PIN H19 IOSTANDARD LVCMOS33 } [get_ports {VGA_R[1]}]
set_property -dict { PACKAGE_PIN J19 IOSTANDARD LVCMOS33 } [get_ports {VGA_R[2]}]
set_property -dict { PACKAGE_PIN N19 IOSTANDARD LVCMOS33 } [get_ports {VGA_R[3]}]

## GREEN
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports {VGA_G[0]}]
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports {VGA_G[1]}]
set_property -dict { PACKAGE_PIN G17 IOSTANDARD LVCMOS33 } [get_ports {VGA_G[2]}]
set_property -dict { PACKAGE_PIN D17 IOSTANDARD LVCMOS33 } [get_ports {VGA_G[3]}]

## BLUE
set_property -dict { PACKAGE_PIN N18 IOSTANDARD LVCMOS33 } [get_ports {VGA_B[0]}]
set_property -dict { PACKAGE_PIN L18 IOSTANDARD LVCMOS33 } [get_ports {VGA_B[1]}]
set_property -dict { PACKAGE_PIN K18 IOSTANDARD LVCMOS33 } [get_ports {VGA_B[2]}]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports {VGA_B[3]}]

## HORIZONTAL AND VERTICAL SYNC
set_property -dict { PACKAGE_PIN P19 IOSTANDARD LVCMOS33 } [get_ports VGA_HS]
set_property -dict { PACKAGE_PIN R19 IOSTANDARD LVCMOS33 } [get_ports VGA_VS]


set_property -dict { PACKAGE_PIN J3 IOSTANDARD LVCMOS33 } [get_ports vauxp6]
set_property -dict { PACKAGE_PIN K3 IOSTANDARD LVCMOS33 } [get_ports vauxn6]
set_property -dict { PACKAGE_PIN L3 IOSTANDARD LVCMOS33 } [get_ports vauxp14]
set_property -dict { PACKAGE_PIN M3 IOSTANDARD LVCMOS33 } [get_ports vauxn14]
set_property -dict { PACKAGE_PIN M2 IOSTANDARD LVCMOS33 } [get_ports vauxp7]
set_property -dict { PACKAGE_PIN M1 IOSTANDARD LVCMOS33 } [get_ports vauxn7]
