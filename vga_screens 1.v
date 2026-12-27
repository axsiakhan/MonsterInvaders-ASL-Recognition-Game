`timescale 1ns / 1ps

//vga_screens.v - draws the 4 game screens (title, play, game over, win)

//For letter's and number's shape
//it basically stores the pixel pattern for letters,numbers and heart and gives us the requested pattern
module font_rom(
    input wire [4:0]g, //the character that we want, size 5 as max possible 32 characters (RIGHT NOW) 
    input wire [2:0] row, //the row of the character we want
    output wire [7:0] bits); // the symbol itself; basically the pixels that are ON on that row
    
    reg[63:0] d; // the whole symbol 8x8
    always @(*) case(g) //picking the symbol
        5'd0: d=64'h3C666E7666663C00; // 0..represents the 64 bit pattern for the symbol
        5'd1: d=64'h1838181818187E00; // 1
        5'd2: d=64'h3C66060C18307E00; // 2
        5'd3: d=64'h3C66061C06663C00; // 3
        5'd4: d=64'h0C1C3C6C7E0C0C00; // 4
        5'd5: d=64'h7E607C0606663C00; // 5
        5'd6: d=64'h3C607C6666663C00; // 6
        5'd7: d=64'h7E060C1830303000; // 7
        5'd8: d=64'h3C66663C66663C00; // 8
        5'd9: d=64'h3C66663E060C3800; // 9
        5'd10: d=64'h183C66667E666600; // A
        5'd11: d=64'h7C66667C66667C00; // B
        5'd12: d=64'h3C66606060663C00; // C
        5'd13: d=64'h786C6666666C7800; // D
        5'd14: d=64'h7E60607C60607E00; // E
        5'd15: d=64'h3C66606E66663E00; // G
        5'd16: d=64'h3C18181818183C00; // I
        5'd17: d=64'h6060606060607E00; // L
        5'd18: d=64'h63777F6B63636300; // M
        5'd19: d=64'h66767E7E6E666600; // N
        5'd20: d=64'h3C66666666663C00; // O
        5'd21: d=64'h7C66667C60606000; // P
        5'd22: d=64'h7C66667C6C666600; // R
        5'd23: d=64'h3C66603C06663C00; // S
        5'd24: d=64'h7E18181818181800; // T
        5'd25: d=64'h6666666666663C00; // U
        5'd26: d=64'h66666666663C1800; // V
        5'd27: d=64'h6363636B7F776300; // W
        5'd28: d=64'h6666663C18181800; // Y
        5'd30: d=64'h006CFEFE7C381000; // heart
        default: d=64'h0; // 29=space, everything else blank, e.g. space between GAME OVER
    endcase
    assign bits=d[63-8*row -: 8]; //formula for selecting just the row that we want; e.g. if row=4, selected d[31:24] -> 8'h&E; indexed part-select
endmodule 

//For strings, for e.g. positions M O N together for MONSTERS
module text_line #(
    parameter N=1, //N=Number of characters
    parameter SH=1) //SH= Scaling Factor
    (input[9:0] px,py,x0,y0, //px: Current x cor, py: Current y cor, x0: Starting x cor of text, y0: starting y cor of test, str:m the character, on:whether the current pixel should be lit or not 
    //px py are screen pixels, x0 y0 are word's pixels
    
    input[5*N-1:0] str, //each chracter requires 5 bits, so 5N
    output on); // draws N glyphs, each 8<<SH pixels wide
    
    //need relative distances because the module needs to know where the current pixel lies inside the word, not just the screen
    wire[9:0] rx=px-x0; // pixel x relative to the text start
    wire[9:0] ry=py-y0; // pixel y relative to the text start
    //pixel not to the left of the text, right of the text, 
    wire inside;
    assign inside =(px>=x0)&&(py>=y0)&&(rx<(N<<(3+SH)))&&(ry<(8<<SH)); // is the pixel inside the text box or not
    //each character occupies 8*2^SH screen pixels in width  , total wodth = N*8*2^SH
    wire[9:0] ci=rx>>(3+SH); // which character of the text we are in
    wire[2:0] col=rx>>SH; // column inside that symbol
    wire[2:0] row=ry>>SH; // row inside that symbol
    wire[4:0] g=str[5*(N-1-ci) +:5]; //symbol number of that character (first char is leftmost)
    wire[7:0] bits; // the 8 pixels of this symbol's row
    
    font_rom f(.g(g),.row(row),.bits(bits)); //to look the symbol   up
    assign on=inside&&bits[7-col]; // pixel is on if inside the box and the symbol bit is 1
endmodule

//Draws the monster..enlarges it into a 64x64 screen aswell
module monster_px(
    input[9:0] px,py,x0,y0, 
    output body, 
    output eye); //body and eye are boolean
    wire[9:0] rx=px-x0; 
    wire[9:0] ry=py-y0; 
    wire inside=(px>=x0)&&(py>=y0)&&(rx<64)&&(ry<64); //inside the screen? 64 cause thats the monster's size
    wire[2:0] col = rx>>3; //monster's column 
    wire[2:0] row = ry>>3; //monster's row 
    reg[7:0] r; // one row of monster
    always @(*) case(row) // the monster shape, 1=body pixel
    3'd0:r=8'h18; // ...XX...
    3'd1:r=8'h3C; // ..XXXX..
    3'd2:r=8'h7E; // .XXXXXX.
    3'd3:r=8'hDB; // XX.XX.XX 
    3'd4:r=8'hFF; // XXXXXXXX
    3'd5:r=8'h24; // ..X..X..
    3'd6:r=8'h5A; // .X.XX.X.
    default: r=8'hA5; // X.X..X.X  legs
    endcase 
    assign body=inside&&r[7-col]; // body pixel
    assign eye=inside&&(row==3'd3)&&(col==3'd2||col==3'd5); //eye pixel
endmodule // end monster_px


module vga_screens(
    input clk,
    input [1:0] state,//game state: 0 idle, 1 play, 2 game over, 3 win
    input [4:0] target,//current monster symbol 
    input [1:0] pos,//monster height: 0 = top ... 3 = ground
    input [1:0] lives,//lives left (0..3)
    input [3:0] score,//score (0..9)
    input [1:0] level,//speed level 0..2
    input ev_hit,//1-clock pulse: monster destroyed
    input ev_miss,//1-clock pulse: monster reached ground
    output reg hsync,//when one horizontal scan ends
    output reg vsync,//when a frame ends...vertical
    output reg [3:0] vga_r,vga_g,vga_b // VGA colours, 4 bits each, 2^12 combinations
    );
    
    localparam [4:0] G_A=10,G_B=11,G_C=12,G_D=13,G_E=14,G_G=15,G_I=16,G_L=17,G_M=18,G_N=19,G_O=20,G_P=21,G_R=22,G_S=23,G_T=24,G_U=25,G_V=26,G_W=27,G_Y=28,G_SP=29,G_H=30; // symbol numbers for letters
    
    reg[1:0] div=0; //divides 100 MHz by 4 to get 25 MHz pixel rate
    reg[9:0] x=0,y=0; //current pixel column,row 
    reg[7:0] frame=0; //frame counter,used for blinking and colour cycling..0 to 255
    reg[4:0] ftime=0; //how many frames the hit/miss flash still lasts
    reg fgood=0; //1=last flash was a hit (green), 0= miss (red)
    wire px_en=(div==2'd3); // 1 once every 4 clocks=one new pixel
    
    always @(posedge clk) begin
        div<=div+1; //0,1,2,3,0,...
        if(ev_hit) begin 
            ftime<=5'd20; 
            fgood<=1'b1; 
        end // hit:start green flash
        else if(ev_miss) begin 
            ftime<=5'd20; 
            fgood<=1'b0; 
        end // miss: start red flash
        
        //updating the pixel's cordinates
        if(px_en) begin //only move once per pixel when it becomes 1
            if(x==10'd799) begin //end of a line
                x<=0;
                if(y==10'd524)
                    y<=0; // end of frame
                else
                    y<=y+1; //otherwise next line
                if(y==10'd480) begin
                    frame<=frame+1;
        
                    if(ftime!=0&&!ev_hit&&!ev_miss)
                        ftime<=ftime-1; //if tiner isnt at 0 and no new event
                end // once per frame: advance counters
            end
            else
                x<=x+1; // next pixel on the line
        end
    end 
    
    wire blink=~frame[5]; // slow blinking signal for "PRESS START"
   //basically decides where the monster should be drawn horizontally...then vertically..using target 
    //addding 24 cause we dont want it on the left edge
    wire[9:0] mx=10'd24+({5'd0,target-5'd1}<<5); // monster x: depends on its symbol, so it varies
    wire[9:0] my=10'd52+pos*10'd80; // monster y: 4 steps down the sky
    reg[4:0] mg; //symbol shown on the monster's sign
    
    always @* case(target) // symbol code to symbol number, recalculated whenvevr n input in the block changes
        5'd1: mg=0; 
        5'd2: mg=1; 
        5'd3: mg=2; 
        5'd4: mg=3; 
        5'd5: mg=4; // 0 1 2 3 4
        5'd6: mg=6; 
        5'd7: mg=7; 
        5'd8: mg=8; 
        5'd9: mg=9; // 6 7 8 9
        5'd10: mg=G_A; 
        5'd11: mg=G_B; 
        5'd12: mg=G_C; 
        5'd13: mg=G_D; 
        5'd14: mg=G_E; // A b C d E
        5'd15: mg=G_I; 
        5'd16: mg=G_L; 
        5'd17: mg=G_U; 
        5'd18: mg=G_Y; // I L U y
        default: mg=G_SP; // nothing
    endcase 
    
    wire t_mon,t_inv,t_ps,t_go,t_sc,t_win,t_hs,t_hl,t_hv,t_hh,t_sym; // "text pixel on" signals
    
    //t_mon whether the pixel belongs to the text
    text_line #(7,3) u1(x,y,10'd96,10'd50,{G_M,G_O,G_N,G_S,G_T,G_E,G_R},t_mon); // title: MONSTER
    text_line #(8,3) u2(x,y,10'd64,10'd130,{G_I,G_N,G_V,G_A,G_D,G_E,G_R,G_S},t_inv); // title: INVADERS
    text_line #(11,2) u3(x,y,10'd144,10'd350,{G_P,G_R,G_E,G_S,G_S,G_SP,G_S,G_T,G_A,G_R,G_T},t_ps); // PRESS START
    text_line #(9,3) u4(x,y,10'd32,10'd100,{G_G,G_A,G_M,G_E,G_SP,G_O,G_V,G_E,G_R},t_go); // GAME OVER
    text_line #(7,3) u5(x,y,10'd96,10'd100,{G_Y,G_O,G_U,G_SP,G_W,G_I,G_N},t_win); // YOU WIN
    text_line #(7,2) u6(x,y,10'd208,10'd230,{G_S,G_C,G_O,G_R,G_E,G_SP,{1'b0,score}},t_sc); // big SCORE n (end screens)
    text_line #(7,1) u7(x,y,10'd16,10'd12,{G_S,G_C,G_O,G_R,G_E,G_SP,{1'b0,score}},t_hs); // HUD: SCORE n
    text_line #(4,1) u8(x,y,10'd240,10'd12,{G_L,G_V,G_SP,{3'b0,level}+5'd1},t_hl); // HUD: LV n (level 1-3)
    text_line #(5,1) u9(x,y,10'd392,10'd12,{G_L,G_I,G_V,G_E,G_S},t_hv); // HUD: LIVES
    text_line #(3,2) u10(x,y,10'd496,10'd4,{G_H,(lives>=2)?G_H:G_SP,(lives>=3)?G_H:G_SP},t_hh); // HUD: hearts, one per life
    text_line #(1,2) u11(x,y,mx+10'd16,my+10'd72,mg,t_sym); // the symbol written on the monster's sign
    
    wire b1,e1,b2,e2,b3,e3,bp,ep; //pixel signals
    
    monster_px m1(x,y,10'd128,10'd230,b1,e1); // title monster 1
    monster_px m2(x,y,10'd288,10'd230,b2,e2); // title monster 2
    monster_px m3(x,y,10'd448,10'd230,b3,e3); // title monster 3
    monster_px mp(x,y,mx,my,bp,ep); // the falling monster
    
    //pattern for making a star
    wire star=(y<10'd416)&&(x[5:0]==6'd37)&&(y[5:0]==({x[9:6],2'b0}^6'd21)); // sparse stars
    
    //pattern for making a moon
    wire signed [10:0] dx=$signed({1'b0,x})-11'sd560; // distance to moon centre, x
    wire signed [10:0] dy=$signed({1'b0,y})-11'sd110; // distance to moon centre, y
    wire signed [10:0] dx2=dx+11'sd14; // distance to the "bite" circle, x
    wire signed [10:0] dy2=dy+11'sd8; // distance to the "bite" circle, y
    wire [21:0] d1=dx*dx+dy*dy; // squared distance to moon; storing sum of 11 bit distances
    wire [21:0] d2=dx2*dx2+dy2*dy2; // squared distance to bite
    wire moon=(d1<22'd1296)&&(d2>=22'd1100); // crescent moon = big circle minus the bite
    //CRESCENT = LARGER CIRCLE - OVERLAPPING SMALLER CIRCLE
    
    wire ground=(y>=10'd416)&&(state<2'd2); //ground only on title and play screens, state is 0 or 1 
    wire danger=(state==2'd1)&&(pos==2'd3)&&frame[4]; //monster at the bottom: ground blinks red
    wire board=(x>=mx)&&(x<mx+10'd64)&&(y>=my+10'd64)&&(y<my+10'd112); //white sign under the monster
    //monster changes colour with level
    wire[11:0] mcol=(level==0)?12'h4F4:(level==1)?12'hFA2:12'hF44;//monster colour: green, orange, red as levels rise
    reg[11:0] col; // final colour of this pixel
    
    always @(*) begin // pick the colour, later lines are drawn on top of earlier ones
        //col stores the 21 bit rgb colour for the current pixel
        //col has the 12 bit colour
        col={4'd1+{2'b0,y[8:7]},{2'b0,y[8:7]},4'd4+{1'b0,y[8:6]}}; // night sky,lighter towards the bottom
        if(star) 
            col=12'hFFF; //stars
        if(moon) 
            col=12'hFFB; //moon
        if(ground) begin //ground area
        col=(y[4]^x[5])?12'h642:12'h853; //brick pattern of dirt
        if(y<10'd424) 
        col=danger?12'hF22:(ftime!=0)?(fgood?12'h0F0:12'hF00):12'h2C2; // grass line (flashes on hit/miss/danger)
    end
    
    case(state) // draw the screen that belongs to the game state
        2'd0: begin //TITLE SCREEN
        if(b1||b2||b3) 
        col=mcol; //monster(level colour)
        if(b1) 
        col=12'h4F4; //monster 1 green
        if(b2) 
        col=12'hFA2; //monster 2 orange
        if(b3) 
        col=12'hF44; //monster 3 red
        if(e1||e2||e3) 
        col=12'hFFF; //white eyes
        if(t_mon) 
        col=12'h5F5; //MONSTER in green
        if(t_inv) 
        col=12'hFD3; //INVADERS in yellow
        if(t_ps&&blink) col=12'hFFF; //PRESS START blinking
    end
        2'd1: begin //PLAY SCREEN
            if(y<10'd40) col=(y>=10'd38)?12'h66F:12'h113; // dark HUD bar with a blue line under it
            if(board) col=12'hFFF; // white sign
            if(bp) col=mcol; // monster body
            if(ep) col=12'hFFF; // monster eyes
            if(t_sym) col=12'h006; // symbol in dark blue on the sign
            if(t_hs||t_hl||t_hv) col=12'hFFF; // HUD text in white
            if(t_hh) col=12'hF35; // hearts in pink-red
        end 
        2'd2: begin //GAME OVER SCREEN
            col=12'h200; //dark red background
            if(t_go) col=12'hF33; //GAME OVER in red
            if(t_sc) col=12'hFFF; //final score in white
            if(t_ps&&blink) col=12'hFD3; //PRESS START blinking in yellow
        end 
        default: begin //WIN SCREEN
            if(t_win) col={frame[6:3],~frame[5:2],4'hF}; // YOU WIN in cycling colours
            if(t_sc) col=12'hFD3; // score in gold
            if(t_ps&&blink) col=12'hFFF; // PRESS START blinking
        end 
    endcase 
    end 
    always @(posedge clk) if(px_en) begin // register outputs once per pixel
        hsync<=~(x>=10'd656&&x<10'd752); // hsync is low for 96 pixels
        vsync<=~(y>=10'd490&&y<10'd492); // vsync is low for 2 lines
        {vga_r,vga_g,vga_b}<=(x<10'd640&&y<10'd480)?col:12'h000; //colour in the visible area, black outside
     end 
endmodule 
