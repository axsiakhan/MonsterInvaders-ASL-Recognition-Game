`timescale 1ns / 1ps
// flex_xadc.v - reads 3 flex sensors with the Basys-3 XADC
//   pinky  : JXADC pin 1 (signal), pin 7  to GND   (VAUX6)
//   middle : JXADC pin 2 (signal), pin 8  to GND   (VAUX14)
//   index  : JXADC pin 3 (signal), pin 9  to GND   (VAUX7)
//   each: 3V3 (pin 6) - flex sensor - signal pin - resistor - GND (pin 5)
//   Keep all fingers straight at power-up / when pressing btnU.
module flex_xadc #(
    parameter WAIT_CYCLES = 25_000_000,   // 0.25 s at 100 MHz
    parameter [11:0] DELTA_ON  = 12'd400, // ~0.10 V change  -> bent
    parameter [11:0] DELTA_OFF = 12'd200  // ~0.05 V change  -> straight again
) (
    input  wire        clk,               // 100 MHz
    input  wire        rst,               // 1 = measure the straight reading again
    input  wire        vauxp6,  vauxn6,   // pinky  sensor  (JXADC pin 1 / pin 7)
    input  wire        vauxp14, vauxn14,  // middle sensor  (JXADC pin 2 / pin 8)
    input  wire        vauxp7,  vauxn7,   // index  sensor  (JXADC pin 3 / pin 9)
    output reg         bent_m,            // 1 = middle finger bent
    output reg  [11:0] adc_m,
    output reg         bent_i,            // 1 = index  finger bent
    output reg         bent_p,            // 1 = pinky  finger bent
    output reg  [11:0] adc_i,             // raw readings (for checking / LEDs)
    output reg  [11:0] adc_p,
    output reg         ready              // 1 = straight reading has been stored
);
    initial begin
        bent_i = 0; bent_p = 0; bent_m = 0; adc_m = 0; adc_i = 0; adc_p = 0; ready = 0;
    end

    //---- 1. the XADC block, set up to convert the two channels forever -----
    wire        eoc, drdy;
    wire [4:0]  channel;
    wire [15:0] do_out;
    reg [6:0] daddr = 7'h00;
    reg       den   = 1'b0;

    XADC #(
        .INIT_40(16'h0000),   // no averaging
        .INIT_41(16'h2F0F),   // continuous sequence mode, alarms off
        .INIT_42(16'h2000),   // ADC clock = 100 MHz / 32 = 3.1 MHz (must be < 5.2 MHz)
        .INIT_48(16'h0000),   // no internal channels (temperature etc.)
        .INIT_49(16'h40C0),   // convert VAUX6, VAUX7, VAUX14 (bits 6, 7, 14)
        .INIT_4F(16'h40C0)    // longer settling time for all three
    ) u_xadc (
        .DCLK(clk), .RESET(1'b0),
        .VP(1'b0), .VN(1'b0),
        .VAUXP({1'b0, vauxp14, 6'b0, vauxp7, vauxp6, 6'b0}),          // bits 14, 7, 6 of 16
        .VAUXN({1'b0, vauxn14, 6'b0, vauxn7, vauxn6, 6'b0}),
        .CONVST(1'b0), .CONVSTCLK(1'b0),
        .DADDR(daddr), .DEN(den), .DWE(1'b0), .DI(16'h0000),
        .DO(do_out), .DRDY(drdy),
        .EOC(eoc), .CHANNEL(channel),
        .ALM(), .BUSY(), .EOS(), .OT(), .MUXADDR(),
        .JTAGBUSY(), .JTAGLOCKED(), .JTAGMODIFIED()
    );

    //---- 2. read each result when its conversion is finished ---------------
    // EOC pulses when a conversion ends; CHANNEL says which one. The result
    // sits in the register with that same address.
    always @(posedge clk) begin
        den <= eoc;
        if (eoc) daddr <= {2'b00, channel};
    end

    always @(posedge clk) begin
        if (drdy) begin
            if      (daddr == 7'h16) adc_p <= do_out[15:4];   // VAUX6  = pinky  (pin 1)
            else if (daddr == 7'h1E) adc_m <= do_out[15:4];   // VAUX14 = middle (pin 2)
            else if (daddr == 7'h17) adc_i <= do_out[15:4];   // VAUX7  = index  (pin 3)
        end
        
    end

    //---- 3. remember the "straight" reading after reset -------------------
    reg [24:0] wait_cnt = 0;
    reg [11:0] base_i = 0, base_p = 0, base_m = 0;
    always @(posedge clk) begin
        if (rst) begin
            wait_cnt <= 0;
            ready    <= 1'b0;
        end else if (!ready) begin
            wait_cnt <= wait_cnt + 1'b1;
            if (wait_cnt == WAIT_CYCLES) begin
                base_i <= adc_i;
                base_p <= adc_p;
                base_m <= adc_m;
                ready  <= 1'b1;
            end
        end
    end

    //---- 4. bent / straight, with two limits so it does not flicker --------
    wire [11:0] diff_i = (adc_i >= base_i) ? (adc_i - base_i) : (base_i - adc_i);
    wire [11:0] diff_p = (adc_p >= base_p) ? (adc_p - base_p) : (base_p - adc_p);

    wire [11:0] diff_m = (adc_m >= base_m) ? (adc_m - base_m) : (base_m - adc_m);

    always @(posedge clk) begin
        if (!ready) begin
            bent_i <= 1'b0;
            bent_p <= 1'b0;
            bent_m <= 1'b0;
        end else begin
            if      (diff_m > DELTA_ON)  bent_m <= 1'b1;
            else if (diff_m < DELTA_OFF) bent_m <= 1'b0;

            if      (diff_i > DELTA_ON)  bent_i <= 1'b1;
            else if (diff_i < DELTA_OFF) bent_i <= 1'b0;

            if      (diff_p > DELTA_ON)  bent_p <= 1'b1;
            else if (diff_p < DELTA_OFF) bent_p <= 1'b0;
        end
    end
endmodule
