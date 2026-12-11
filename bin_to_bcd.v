`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 01:46:30 PM
// Design Name: 
// Module Name: bin_to_bcd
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

module bin_to_bcd(
    input [7:0] bin_in,
    output reg [3:0] hundreds,
    output reg [3:0] tens,
    output reg [3:0] ones
);
    integer i;
    always @(bin_in) begin
        hundreds = 4'd0;
        tens = 4'd0;
        ones = 4'd0;
        for (i = 7; i >= 0; i = i - 1) begin
            // Adjust hundreds
            if (hundreds >= 5)
                hundreds = hundreds + 3;
            // Adjust tens
            if (tens >= 5)
                tens = tens + 3;
            // Adjust ones
            if (ones >= 5)
                ones = ones + 3;
            
            // Shift left
            hundreds = {hundreds[2:0], tens[3]};
            tens = {tens[2:0], ones[3]};
            ones = {ones[2:0], bin_in[i]};
        end
    end
endmodule
