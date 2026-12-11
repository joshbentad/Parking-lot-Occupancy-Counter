`timescale 1ns / 1ps

module timer_parameter #(
    parameter FINAL_VALUE = 1_999_999
)(
    input clk,
    input reset_n,
    input enable,
    output done
);

    // Calculate required register width dynamically based on FINAL_VALUE
    localparam BITS = $clog2(FINAL_VALUE + 1);

    reg [BITS-1:0] Q_reg, Q_next;

    always @(posedge clk, negedge reset_n) begin
        if (~reset_n)
            Q_reg <= 0;
        else if (enable)
            Q_reg <= Q_next;
        else
            Q_reg <= Q_reg;
    end

    // Next state logic
    always @(*) begin
        if (Q_reg == FINAL_VALUE)
            Q_next = 0;
        else
            Q_next = Q_reg + 1'b1;
    end

    // Output logic: Done signal pulses high when terminal count is reached
    assign done = (Q_reg == FINAL_VALUE);

endmodule
