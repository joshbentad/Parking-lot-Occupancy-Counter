`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 12:57:46 PM
// Design Name: 
// Module Name: parking_fsm_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module parking_lot_top(
    input clk,
    input reset_n,
    input btnl,          // Left button (Sensor A)
    input btnr,          // Right button (Sensor B)
    output [6:0] seg,
    output [7:0] an      // Declare all 8 anodes to prevent floating pins
);

    wire debounced_a, debounced_b;
    wire car_enter, car_exit;
    wire [7:0] car_count;
    wire [3:0] hundreds_bcd, tens_bcd, ones_bcd;

 
    debouncer_delayed deb_a (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnl),
        .debounced(debounced_a)
    );


    debouncer_delayed deb_b (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnr),
        .debounced(debounced_b)
    );


    parking_fsm fsm_inst (
        .clk(clk),
        .reset_n(reset_n),
        .a(debounced_a),
        .b(debounced_b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    udl_counter #(.BITS(8)) car_counter (
        .clk(clk),
        .reset_n(reset_n),
        .enable(car_enter | car_exit),
        .up(car_enter),          
        .load(1'b0),
        .D(8'h00),
        .Q(car_count)
    );

   
    bin_to_bcd bcd_conv (
        .bin_in(car_count),
        .hundreds(hundreds_bcd),
        .tens(tens_bcd),
        .ones(ones_bcd)
    );

   
    reg [19:0] refresh_counter = 0;
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            refresh_counter <= 0;
        else
            refresh_counter <= refresh_counter + 1;
    end
    
    wire [1:0] digit_sel = refresh_counter[19:18];

    reg [3:0] active_nibble;
    reg [2:0] active_sel_anode;

    always @(*) begin
        case (digit_sel)
            2'b00: begin
                active_nibble    = ones_bcd;
                active_sel_anode = 3'b110; 
            end
            2'b01: begin
                active_nibble    = tens_bcd;
                active_sel_anode = 3'b101; 
            end
            2'b10: begin
                active_nibble    = hundreds_bcd;
                active_sel_anode = 3'b011; 
            end
            default: begin
                active_nibble    = ones_bcd;
                active_sel_anode = 3'b111; 
            end
        endcase
    end

  
    assign an = {5'b11111, active_sel_anode};


    reg [6:0] s_seg;
    always @(*) begin
        case(active_nibble)
            4'd0: s_seg = 7'b1000000; // 0
            4'd1: s_seg = 7'b1111001; // 1
            4'd2: s_seg = 7'b0100100; // 2
            4'd3: s_seg = 7'b0110000; // 3
            4'd4: s_seg = 7'b0011001; // 4
            4'd5: s_seg = 7'b0010010; // 5
            4'd6: s_seg = 7'b0000010; // 6
            4'd7: s_seg = 7'b1111000; // 7
            4'd8: s_seg = 7'b0000000; // 8
            4'd9: s_seg = 7'b0010000; // 9
            default: s_seg = 7'b1111111;
        endcase
    end

    assign seg = s_seg;

endmodule