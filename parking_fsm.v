`timescale 1ns / 1ps
module parking_fsm(
    input clk,
    input reset_n,
    input a,
    input b,
    output reg car_enter,
    output reg car_exit
);

    reg [2:0] state_reg, state_next;
    
    localparam [2:0] 
        IDLE = 3'b000,
        E1   = 3'b001,
        E2   = 3'b010,
        E3   = 3'b011,
        X1   = 3'b100,
        X2   = 3'b101,
        X3   = 3'b110;

    // Sequential state register
    always @(posedge clk, negedge reset_n) begin
        if (~reset_n)
            state_reg <= IDLE;
        else
            state_reg <= state_next;
    end

    // Next state and output logic
    always @(*) begin
        state_next = state_reg;
        car_enter  = 1'b0;
        car_exit   = 1'b0;
        
        case (state_reg)
            IDLE: begin
                if ({a, b} == 2'b10)
                    state_next = E1;
                else if ({a, b} == 2'b01)
                    state_next = X1;
            end
            
            // Entering Path
            E1: begin
                if ({a, b} == 2'b11)
                    state_next = E2;
                else if ({a, b} == 2'b00)
                    state_next = IDLE; // Aborted
            end
            E2: begin
                if ({a, b} == 2'b01)
                    state_next = E3;
            end
            E3: begin
                if ({a, b} == 2'b00) begin
                    state_next = IDLE;
                    car_enter  = 1'b1; // Pulse on complete entry
                end
            end
            
            // Exiting Path
            X1: begin
                if ({a, b} == 2'b11)
                    state_next = X2;
                else if ({a, b} == 2'b00)
                    state_next = IDLE; // Aborted
            end
            X2: begin
                if ({a, b} == 2'b10)
                    state_next = X3;
            end
            X3: begin
                if ({a, b} == 2'b00) begin
                    state_next = IDLE;
                    car_exit   = 1'b1; // Pulse on complete exit
                end
            end
            
            default: state_next = IDLE;
        endcase
    end

endmodule