# Monster Invaders: ASL Glove Game

A Verilog game for the Basys 3 FPGA. A monster carrying a symbol advances across the display, and you make the matching hand sign before it reaches the end. Built as a Digital Logic Design project at Habib University.

## Features

- Sign input from a glove with an index-finger flex sensor and copper contact pads
- Switch input for playing without the glove
- Moore-style FSM with `IDLE`, `PLAY` and `GAME_OVER` states
- Random symbols from a 5-bit LFSR
- Debounced glove inputs and synchronised buttons
- VGA, seven-segment and LED output

## Hardware

- Basys 3 board (XC7A35T)
- Flex sensor with a resistor, read through the XADC: `3V3 - sensor - signal - resistor - GND`, signal on JXADC pin 3, pin 9 to GND
- Copper pads for the index, middle, ring and pinky tips on JB1 to JB4, with the thumb pad connected to GND
- VGA monitor

## Build

1. Open `project_12.xpr` in Vivado.
2. Check that the top module is `game_top_v1`.
3. Run synthesis, implementation and bitstream generation.
4. Program the board.

Keep your fingers straight at power-up or when pressing `btnU`, so the flex sensor can calibrate.

## Controls

| Control | Action |
|---|---|
| `btnC` | Start or restart |
| `btnU` | Reset and recalibrate |
| `btnD` | End the game |
| `sw[15]` | Up: glove. Down: enter the symbol code (1 to 18) on `sw[4:0]` |
| `sw[14]` | Echo mode: show the current sign |
| `sw[13]` | Show lives and score during play |
| `sw[12]` | Debug readings on the LEDs |

## Gameplay

You have 3 lives. The monster moves one step every 6 seconds. A correct sign scores a point (up to 9), and a monster that gets past costs a life.

With the glove, the symbols are **1, 2, 6, 7, 8 and 9**. With switches, all 18 symbol codes can appear.

## Files

| File | Contents |
|---|---|
| `game_v1.v` | Top module and game logic |
| `common_modules.v` | Sign decoder, debounce, button pulse, tick and display driver |
| `flex_xadc.v` | Flex sensor reading and calibration |
| `vga_screens 1.v` | VGA screens and graphics |
| `flex_test_top.v` | Stand-alone flex sensor test |
| `basys3.xdc` | Pin constraints |

## Team

Aasia Khan, Zoya Fatima, Anaya Hussain and Azlan Ansari.
