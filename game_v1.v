`timescale 1ns / 1ps
//============================================================================
// game_v1.v  -  VERSION 1 = THE DEMO VERSION  (about 70 % of the game logic)
//
// TWO THINGS TO SHOW IN THE DEMO
//   PART 1 (echo mode, sw[14] up) : make a sign on the glove -> the symbol
//          appears on the Basys-3 7-segment display.
//   PART 2 (game, sw[14] down, press btnC) : a random symbol appears on the
//          LEFT digit and moves RIGHT one digit per step. Make the matching
//          sign before it reaches the right digit and you score +1 (new
//          symbol on the left). If it lands on the right digit you lose a
//          life. 3 lives, then GAME OVER (display shows LLLL).
//
// NOT IN V1 (it is in v2): hold-filter, wrong-sign event, speed levels, WIN.
//
// FSM:
//      +------+  start   +------+  lives == 0  +-----------+
//      | IDLE |--------->| PLAY |------------->| GAME_OVER |
//      +------+          +------+              +-----------+
//                            ^        start          |
//                            +-----------------------+
//============================================================================
module game_logic_v1 (
    input  wire       clk,         // 100 MHz
    input  wire       rst,         // 1 = reset
    input  wire       start,       // 1-clock pulse: start / restart
    input  wire       quit,        // 1-clock pulse: end the game now (keeps lives + score)
    // Which symbols may appear as monsters. Bit n = symbol code n+1.
    // 18'h3FFFF = all 18.   18'h0808 = only '3' (code 4) and 'C' (code 12).
    input  wire [17:0] mask,
    input  wire       tick,        // 1-clock pulse: monster may fall one step
    input  wire [4:0] sign_code,   // symbol the glove makes (1..18)
    input  wire       sign_valid,  // 1 = a known sign is being made

    output reg  [1:0] state,       // 0=IDLE 1=PLAY 2=GAME_OVER
    output reg  [4:0] target,      // symbol of the current monster (1..18)
    output reg  [1:0] pos,         // 0 = left digit ... 3 = right digit (ground)
    output reg  [1:0] lives,       // 3,2,1,0
    output reg  [3:0] score,       // monsters killed (stops at 9)
    output reg        ev_hit,      // 1-clock pulse: monster killed (sound later)
    output reg        ev_miss      // 1-clock pulse: monster landed  (sound later)
);
    localparam [1:0] S_IDLE = 2'd0, S_PLAY = 2'd1, S_GAME_OVER = 2'd2;

    // ---- random monster generator ----------------------------------------
    // lfsr : 5-bit shift register that cycles through 1..31 in a scrambled
    //        order EVERY clock cycle (so it is impossible to predict).
    // pick : remembers the latest lfsr value that is a legal symbol
    //        (1..18 and allowed by mask). A new monster copies "pick".
    reg [4:0] lfsr;
    reg [4:0] pick;

    always @(posedge clk) begin
        lfsr <= {lfsr[3:0], lfsr[4] ^ lfsr[2]};          // advance the LFSR
        if (lfsr >= 5'd1 && lfsr <= 5'd18 && mask[lfsr - 5'd1])
            pick <= lfsr;                                // legal symbol: remember

        ev_hit  <= 1'b0;                                 // pulses last 1 clock
        ev_miss <= 1'b0;

        if (rst) begin
            state <= S_IDLE; target <= 5'd1; pos <= 2'd0;
            lives <= 2'd3;   score  <= 4'd0;
            lfsr  <= 5'd1;   pick   <= 5'd1;
        end else begin
            case (state)
                //----------------------------------------------------------
                S_IDLE: if (start) begin             // new game
                    lives <= 2'd3; score <= 4'd0; pos <= 2'd0;
                    target <= pick;
                    state  <= S_PLAY;
                end
                //----------------------------------------------------------
                S_PLAY: begin
                    if (quit) begin
                        // END GAME early: go to GAME_OVER, lives and score are kept
                        state <= S_GAME_OVER;
                    end else if (sign_valid && sign_code == target) begin
                        // HIT: the right sign was shown
                        ev_hit <= 1'b1;
                        if (score != 4'd9) score <= score + 4'd1;
                        pos    <= 2'd0;              // new monster at the left
                        target <= pick;
                    end else if (tick) begin
                        if (pos == 2'd3) begin
                            // MISS: monster was already on the ground
                            ev_miss <= 1'b1;
                            pos     <= 2'd0;
                            target  <= pick;
                            if (lives == 2'd1) begin
                                lives <= 2'd0;
                                state <= S_GAME_OVER;
                            end else lives <= lives - 2'd1;
                        end else begin
                            pos <= pos + 2'd1;       // keep falling
                        end
                    end
                end
                //----------------------------------------------------------
                S_GAME_OVER: if (start) begin        // play again
                    lives <= 2'd3; score <= 4'd0; pos <= 2'd0;
                    target <= pick;
                    state  <= S_PLAY;
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule


//============================================================================
// TOP LEVEL (Basys-3)  -  version 1
//
//  CONTROLS
//    btnU  = reset                  btnC = start / restart
//    btnD  = END GAME early (shows LLLL, then lives + score)
//    sw[15]=1 : use the 3 FLEX SENSORS (3, 8, 9, C, I, L monsters)
//    sw[15]=0 : no sensors; the sign is typed in on sw[4:0] as a number
//               (1..18, 0 = none) and all 18 monsters appear
//    sw[14]=1 : ECHO MODE (demo part 1)
//    sw[13]=1 : SCORE VIEW while playing:  lives - - score   (e.g. 3--5)
//    sw[12]=1 : DEBUG: see section 6
//  LEDS (normal)  [2:0] lives bar | [7:4] score | [10] sign valid |
//                 [15:11] symbol code in binary
//============================================================================
module game_top_v1 #(
    parameter TICK_MAX   = 599_999_999,  // 6 s per tick (100 MHz x 6 s)
    parameter DEBOUNCE_N = 2_000_000     // 20 ms glove debounce
) (
    input  wire        clk,
    input  wire        btnU,
    input  wire        btnC,
    input  wire        btnD,             // end the game early (quit)
    input  wire [15:0] sw,
    input  wire [7:0]  pad_n,            // copper pads, ACTIVE-LOW (0 = touching)
    input  wire        vauxp6,  vauxn6,  // index  flex
    input  wire        vauxp14, vauxn14, // pinky  flex
    input  wire        vauxp7,  vauxn7,  // middle flex
    output wire [15:0] led,
    output wire [6:0]  seg,
    output wire [3:0]  an,
    
    
    // VGA outputs
    output wire VGA_HS,
    output wire VGA_VS,
    output wire [3:0] VGA_R,
    output wire [3:0] VGA_G,
    output wire [3:0] VGA_B
);
    // ---- 1. flex sensors -> clean 3-bit bus (copper pads not used) -------
    wire        bent_i, bent_m, bent_p, ready;
    wire [11:0] adc_i, adc_m, adc_p;
    flex_xadc u_flex (
        .clk(clk), .rst(btnU),
        .vauxp6(vauxp6),   .vauxn6(vauxn6),
        .vauxp14(vauxp14), .vauxn14(vauxn14),
        .vauxp7(vauxp7),   .vauxn7(vauxn7),
        .bent_i(bent_i), .bent_m(bent_m), .bent_p(bent_p),
        .adc_i(adc_i),   .adc_m(adc_m),   .adc_p(adc_p), .ready(ready));

    wire [2:0] raw_clean;
    bus_debounce #(.W(3), .N(DEBOUNCE_N)) u_deb (
        .clk(clk), .rst(btnU), .din({bent_i, 1'b0, 1'b0}), .dout(raw_clean));
        
    // Copper pads: convert active-low inputs to active-high
// 1 = touching, 0 = not touching
wire [7:0] pad_raw;
wire [7:0] pad_clean;

assign pad_raw = ~pad_n;

bus_debounce #(.W(8), .N(DEBOUNCE_N)) u_pad_deb (
    .clk(clk),
    .rst(btnU),
    .din(pad_raw),
    .dout(pad_clean)
);

    // ---- 2. input peripheral: bits -> symbol ------------------------------
    wire [4:0] glove_code;
    wire       glove_valid;
    sign_decoder u_dec (.raw(raw_clean), .code(glove_code), .valid(glove_valid));

    // switch fallback: sw[4:0] is the symbol number
    wire       sw_valid  = (sw[4:0] != 5'd0) && (sw[4:0] <= 5'd18);

    // ---- number signs from ONE flex (index) + copper pads -------------------
    // thumb tip pad = GND. pad_clean[n]=1 means that pad touches the thumb.
    //   pad0 = index tip   pad1 = middle tip   pad2 = ring tip   pad3 = pinky tip
    // Each sign must match EXACTLY (other pads untouched).
    //   sign   pattern                              code (display glyph)
    //   1      thumb + middle + ring + pinky          2
    //   2 (=V) thumb + ring + pinky                   3
    //   6 (=W) thumb + pinky                          6
    //   7      thumb + ring                           7
    //   8      thumb + middle                         8
    //   9      index flex bent (or thumb + index pad) 9
    wire       fbent = raw_clean[2];                      // index flex bent
    wire [3:0] tips  = pad_clean[3:0];                    // {pinky, ring, middle, index}
    reg  [4:0] gest_code;
    reg        gest_valid;
    always @* begin
        gest_valid = 1'b1;
        gest_code  = 5'd0;
        if (fbent) begin
            if (tips == 4'b0000) gest_code = 5'd9;                      // 9
            else gest_valid = 1'b0;
        end else begin
            case (tips)
                4'b1110: gest_code = 5'd2;     // 1
                4'b1100: gest_code = 5'd3;     // 2 / V
                4'b1000: gest_code = 5'd6;     // 6 / W
                4'b0100: gest_code = 5'd7;     // 7
                4'b0010: gest_code = 5'd8;     // 8
                //4'b0001: gest_code = 5'd9;     // 9 (index pad)
                default: gest_valid = 1'b0;
            endcase
        end
    end
    // sw[15]=1: glove/pads, sw[15]=0: switches
    wire [4:0] sign_code  = sw[15] ? gest_code  : sw[4:0];
    wire       sign_valid = sw[15] ? gest_valid : sw_valid;

    // ---- 3. start button and game speed ----------------------------------
    wire start, tick, quit;
    btn_pulse u_start (.clk(clk), .btn(btnC), .pulse(start));
    btn_pulse u_quit  (.clk(clk), .btn(btnD), .pulse(quit));
    tick_gen #(.MAX(TICK_MAX)) u_tick (.clk(clk), .rst(btnU), .tick(tick));

    // ---- 4. the game ------------------------------------------------------
    // Sensors only (sw15 up): 3 flex sensors make 3, 8, 9, C, I, L,
    // so only those monsters appear.  Switches (sw15 down): all 18 symbols.
    wire [17:0] sym_mask = sw[15] ? 18'h001E6 : 18'h3FFFF;
    wire [1:0] state, pos, lives;
    wire [4:0] target;
    wire [3:0] score;
    wire       ev_hit, ev_miss;
    game_logic_v1 u_game (
        .clk(clk), .rst(btnU), .start(start), .quit(quit), .mask(sym_mask), .tick(tick),
        .sign_code(sign_code), .sign_valid(sign_valid),
        .state(state), .target(target), .pos(pos), .lives(lives),
        .score(score), .ev_hit(ev_hit), .ev_miss(ev_miss));

    // ---- 5. what each digit shows ----------------------------------------
    localparam [5:0] C_DASH = 6'd19, C_L = 6'd16, C_NUM = 6'd32;

    // GAME OVER timer: counts only while the game is over.
    // go_cnt[28] becomes 1 after ~2.7 s and stays 1 (until the game restarts).
    // So: first "LLLL" for ~2.7 s, then the lives and score stay on screen.
    reg [28:0] go_cnt = 0;
    always @(posedge clk) begin
        if (state != 2'd2)       go_cnt <= 0;
        else if (!go_cnt[28])    go_cnt <= go_cnt + 1;
    end
    reg [5:0] d3, d2, d1, d0;
    always @* begin
        d3 = 6'd0; d2 = 6'd0; d1 = 6'd0; d0 = 6'd0;
        if (sw[14]) begin
            // DEMO PART 1 - ECHO MODE: the sign on all four digits
            if (sign_valid) begin
                d3 = {1'b0, sign_code}; d2 = {1'b0, sign_code};
                d1 = {1'b0, sign_code}; d0 = {1'b0, sign_code};
            end else begin
                d3 = C_DASH; d2 = C_DASH; d1 = C_DASH; d0 = C_DASH;
            end
        end else if (sw[13] && state == 2'd1) begin
            // SCORE VIEW: lives - - score
            d3 = C_NUM + {4'b0, lives};
            d2 = C_DASH; d1 = C_DASH;
            d0 = C_NUM + {2'b0, score};
        end else begin
            // DEMO PART 2 - THE GAME
            case (state)
                2'd0: begin d3 = C_DASH; d2 = C_DASH; d1 = C_DASH; d0 = C_DASH; end
                2'd1: case (pos)                    // monster position
                          2'd0: d3 = {1'b0, target};
                          2'd1: d2 = {1'b0, target};
                          2'd2: d1 = {1'b0, target};
                          2'd3: d0 = {1'b0, target};
                      endcase
                default: begin                              // GAME OVER
                    if (!go_cnt[28]) begin                  // first ~2.7 s: LLLL
                        d3 = C_L; d2 = C_L; d1 = C_L; d0 = C_L;
                    end else begin                          // then:  L lives - score   e.g. L0-5
                        d3 = C_L;
                        d2 = C_NUM + {4'b0, lives};
                        d1 = C_DASH;
                        d0 = C_NUM + {2'b0, score};
                    end
                end
            endcase
        end
    end
    display_driver u_disp (.clk(clk), .d3(d3), .d2(d2), .d1(d1), .d0(d0),
                           .seg(seg), .an(an));

    // ---- 6. LEDs ----------------------------------------------------------
    wire [2:0] lives_bar = (lives == 2'd3) ? 3'b111 :
                           (lives == 2'd2) ? 3'b011 :
                           (lives == 2'd1) ? 3'b001 : 3'b000;
    // sw12 debug: LED2=index LED1=middle LED0=pinky, LED15=ready
    // sw12 + sw5/6/7 : raw reading of index / middle / pinky
   wire [15:0] dbg = sw[8] ? {8'b0, pad_clean} :
                  sw[5] ? {6'b0, adc_i[11:2]} :
                  sw[6] ? {6'b0, adc_m[11:2]} :
                  sw[7] ? {6'b0, adc_p[11:2]} :
                          {ready, 12'b0, raw_clean};
    assign led = sw[12] ? dbg
                        : {sign_code, sign_valid, 2'b00, score, 1'b0, lives_bar};
    
    // ---- 7. VGA display ----------------------------------------
    vga_screens u_vga (
        .clk(clk),
    
        // Game information
        .state(state),
        .target(target),
        .pos(pos),
        .lives(lives),
        .score(score),
        .level(2'd0),       // V1 does not have a level output yet
        .ev_hit(ev_hit),
        .ev_miss(ev_miss),
    
        // Physical VGA outputs
        .hsync(VGA_HS),
        .vsync(VGA_VS),
        .vga_r(VGA_R),
        .vga_g(VGA_G),
        .vga_b(VGA_B)
    );

endmodule