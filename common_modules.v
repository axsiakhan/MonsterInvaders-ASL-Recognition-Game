`timescale 1ns / 1ps
//============================================================================
// common_modules.v  -  helper modules used by BOTH game versions
//
//   1. sign_decoder   (COMBINATIONAL) 3 glove bits -> symbol code 1..18
//   2. bus_debounce   (sequential)    cleans the 3 glove bits
//   3. btn_pulse      (sequential)    push button -> clean 1-cycle pulse
//   4. tick_gen       (sequential)    100 MHz clock -> slow "tick" pulse
//   5. display_driver (sequential)    4 digits -> Basys-3 7-segment display
//
// THE GLOVE HAS 3 INPUT BITS ("raw"), 1 = bent:
//   raw[2] = index, raw[1] = middle, raw[0] = pinky
//
// SYMBOL CODES (what the decoder outputs, and what the game uses everywhere)
//   code : 1  2  3  4  5  6  7  8  9  10 11 12 13 14 15 16 17 18
//   shows: 0  1  2  3  4  6  7  8  9  A  b  C  d  E  I  L  U  y
//   also : O     V           W        F                       Y
//   (code 0 = "no sign" = relaxed open hand)
//============================================================================


//----------------------------------------------------------------------------
// 1. SIGN DECODER  - the INPUT PERIPHERAL logic. Purely combinational:
//    no clock, no memory; the output only depends on the inputs right now.
//    It is a lookup table: one exact bit pattern per sign. If the hand makes
//    a pattern that is NOT in the table, the output is "no sign".
//----------------------------------------------------------------------------
module sign_decoder (
    input  wire [2:0] raw,      // {index, middle, pinky}, 1 = bent
    output reg  [4:0] code,
    output reg        valid
);
    always @* begin
        valid = 1'b1;
        case (raw)
            3'b001: code = 5'd4;    // 3
            3'b010: code = 5'd8;    // 8
            3'b100: code = 5'd9;    // 9 / F
            3'b011: code = 5'd16;   // L
            3'b110: code = 5'd15;   // I
            3'b111: code = 5'd12;   // C
            default: begin code = 5'd0; valid = 1'b0; end  // open hand / unused
        endcase
    end
endmodule


//----------------------------------------------------------------------------
// 2. BUS DEBOUNCE
//    A moving hand makes pads touch/untouch quickly and the 3 bits do not
//    change at exactly the same moment. This module only passes the 3 bits
//    on after they have stayed UNCHANGED for N clock cycles (20 ms by default)
//    So quick glitches and half-way hand positions are ignored.
//    It also contains 2 flip-flops (s1,s2) that make the outside signals safe
//    to use inside the FPGA (a "synchroniser").
//----------------------------------------------------------------------------
module bus_debounce #(
    parameter W = 3,
    parameter N = 2_000_000          // 2,000,000 cycles at 100 MHz = 20 ms
) (
    input  wire         clk,
    input  wire         rst,
    input  wire [W-1:0] din,         // raw bits from the glove
    output reg  [W-1:0] dout         // cleaned bits
);
    reg [W-1:0] s1 = 0, s2 = 0;      // synchroniser flip-flops
    reg [W-1:0] last = 0;            // the value we are timing
    reg [21:0]  cnt  = 0;            // how long "last" has been stable

    always @(posedge clk) begin
        s1 <= din;
        s2 <= s1;
        if (rst) begin
            last <= 0; cnt <= 0; dout <= 0;
        end else if (s2 != last) begin   // value changed: restart the timer
            last <= s2;
            cnt  <= 0;
        end else if (cnt == N - 1) begin // stable long enough: accept it
            dout <= last;
        end else begin
            cnt <= cnt + 1;
        end
    end
endmodule


//----------------------------------------------------------------------------
// 3. BUTTON PULSE : button press -> exactly one clock-cycle pulse
//----------------------------------------------------------------------------
module btn_pulse (
    input  wire clk,
    input  wire btn,
    output wire pulse
);
    reg s1 = 1'b0, s2 = 1'b0, s3 = 1'b0;
    always @(posedge clk) begin
        s1 <= btn;  s2 <= s1;  s3 <= s2;
    end
    assign pulse = s2 & ~s3;         // now 1, before 0  = just pressed
endmodule


//----------------------------------------------------------------------------
// 4. TICK GENERATOR : one pulse every (MAX+1) clock cycles.
//    Board: 100 MHz, MAX = 599_999_999 -> one tick every 6 s.
//    The game uses the tick as its heartbeat for falling.
//----------------------------------------------------------------------------
module tick_gen #(parameter MAX = 24_999_999) (
    input  wire clk,
    input  wire rst,
    output reg  tick
);
    reg [29:0] cnt;   // 30 bits: can count up to ~10 s at 100 MHz
    always @(posedge clk) begin
        if (rst) begin cnt <= 0; tick <= 1'b0; end
        else if (cnt == MAX) begin cnt <= 0; tick <= 1'b1; end
        else begin cnt <= cnt + 1; tick <= 1'b0; end
    end
endmodule


//----------------------------------------------------------------------------
// 5. 7-SEGMENT DISPLAY DRIVER  (OUTPUT PERIPHERAL, sequential)
//    The Basys-3 has 4 digits but only ONE set of segment wires. So we light
//    one digit at a time, very fast (~95 Hz each); your eye sees all four.
//    seg[] and an[] are ACTIVE-LOW (0 = lit / enabled).
//
//    Every digit is given as a 6-bit "display code":
//        0        blank
//        1..18    the 18 glove symbols (see the table at the top)
//        19       '-'
//        20       'P'
//        32..41   plain numbers 0..9   (32 + n)
//    d3 = LEFT-most digit ... d0 = RIGHT-most digit.
//----------------------------------------------------------------------------
module display_driver (
    input  wire       clk,
    input  wire [5:0] d3, d2, d1, d0,
    output reg  [6:0] seg,           // {g,f,e,d,c,b,a}
    output reg  [3:0] an
);
    reg [17:0] refresh = 0;          // free-running counter
    always @(posedge clk) refresh <= refresh + 1;
    wire [1:0] sel = refresh[17:16]; // which digit is lit right now

    reg [5:0] code;
    always @* begin
        case (sel)
            2'd0:    begin an = 4'b1110; code = d0; end
            2'd1:    begin an = 4'b1101; code = d1; end
            2'd2:    begin an = 4'b1011; code = d2; end
            default: begin an = 4'b0111; code = d3; end
        endcase
    end

    always @* begin
        case (code)
            6'd0 : seg = 7'b1111111;                 // blank
            6'd1 , 6'd32: seg = 7'b1000000;          // 0 / O
            6'd2 , 6'd33: seg = 7'b1111001;          // 1
            6'd3 , 6'd34: seg = 7'b0100100;          // 2
            6'd4 , 6'd35: seg = 7'b0110000;          // 3
            6'd5 , 6'd36: seg = 7'b0011001;          // 4
            6'd6 , 6'd38: seg = 7'b0000010;          // 6
            6'd7 , 6'd39: seg = 7'b1111000;          // 7
            6'd8 , 6'd40: seg = 7'b0000000;          // 8
            6'd9 , 6'd41: seg = 7'b0010000;          // 9
            6'd37        : seg = 7'b0010010;         // 5 (score digit only)
            6'd10: seg = 7'b0001000;                 // A
            6'd11: seg = 7'b0000011;                 // b
            6'd12: seg = 7'b1000110;                 // C
            6'd13: seg = 7'b0100001;                 // d
            6'd14: seg = 7'b0000110;                 // E
            6'd15: seg = 7'b1001111;                 // I (left side, not like '1')
            6'd16: seg = 7'b1000111;                 // L
            6'd17: seg = 7'b1000001;                 // U
            6'd18: seg = 7'b0010001;                 // y
            6'd19: seg = 7'b0111111;                 // -
            6'd20: seg = 7'b0001100;                 // P
            default: seg = 7'b1111111;
        endcase
    end
endmodule