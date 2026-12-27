`timescale 1ns / 1ps
// Stand-alone test of the 3 flex sensors (Basys-3)
//   LED0 = index bent, LED1 = pinky bent, LED2 = middle bent, LED15 = ready
//   raw readings: sw0 = index, sw1 = pinky, sw2 = middle (one switch at a time)
//   btnU : measure the straight reading again
module flex_test_top (
    input  wire        clk,
    input  wire        btnU,
    input  wire [2:0]  sw,
    input  wire        vauxp6,  vauxn6,     // index  (JXADC pin 1 / 7)
    input  wire        vauxp14, vauxn14,    // pinky  (JXADC pin 2 / 8)
    input  wire        vauxp7,  vauxn7,     // middle (JXADC pin 3 / 9)
    output wire [15:0] led,
    output reg  [6:0]  seg,
    output wire [3:0]  an
);
    wire        bent_i, bent_m, bent_p, ready;
    wire [11:0] adc_i, adc_m, adc_p;

    flex_xadc u_flex (
        .clk(clk), .rst(btnU),
        .vauxp6(vauxp6),   .vauxn6(vauxn6),
        .vauxp14(vauxp14), .vauxn14(vauxn14),
        .vauxp7(vauxp7),   .vauxn7(vauxn7),
        .bent_i(bent_i), .bent_m(bent_m), .bent_p(bent_p),
        .adc_i(adc_i),   .adc_m(adc_m),   .adc_p(adc_p), .ready(ready));

    assign an = 4'b0000;                     // all digits show the same

    always @* begin
        case ({bent_i, bent_m, bent_p})
            3'b001:  seg = 7'b0110000;       // 3
            3'b010:  seg = 7'b0000000;       // 8
            3'b100:  seg = 7'b0010000;       // 9
            3'b011:  seg = 7'b1000111;       // L
            3'b110:  seg = 7'b1001111;       // I
            3'b111:  seg = 7'b1000110;       // C
            default: seg = 7'b0111111;       // -
        endcase
    end

    assign led = sw[2] ? {6'b0, adc_p[11:2]} :
                 sw[1] ? {6'b0, adc_m[11:2]} :
                 sw[0] ? {6'b0, adc_i[11:2]} :
                         {ready, 12'b0, bent_p, bent_m, bent_i};
endmodule
