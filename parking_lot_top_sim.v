`timescale 1ns / 1ps

module parking_lot_top_sim;

    reg clk;
    reg reset_n;
    reg btnl;
    reg btnr;

    wire [6:0] seg;
    wire [7:0] an;

    // Instantiate the parking lot system
    parking_lot_top uut (
        .clk(clk),
        .reset_n(reset_n),
        .btnl(btnl),
        .btnr(btnr),
        .seg(seg),
        .an(an)
    );

    // Generate 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Delay to allow buttons to debounce (20 ms)
    parameter DELAY = 20_000_000;

    // Simulate a car entering
    task enter_car;
        begin
            btnl = 1;
            #(DELAY);

            btnr = 1;
            #(DELAY);

            btnl = 0;
            #(DELAY);

            btnr = 0;
            #(DELAY);
        end
    endtask

    // Simulate a car exiting
    task exit_car;
        begin
            btnr = 1;
            #(DELAY);

            btnl = 1;
            #(DELAY);

            btnr = 0;
            #(DELAY);

            btnl = 0;
            #(DELAY);
        end
    endtask

    initial begin

        // Initialize inputs
        reset_n = 0;
        btnl = 0;
        btnr = 0;

        #100;
        reset_n = 1;
        #(DELAY);

        // Test 1: First car enters
        enter_car;
        #(DELAY);

        // Test 2: Second car enters
        enter_car;
        #(DELAY);

        // Test 3: Third car enters
        enter_car;
        #(DELAY);

        // Test 4: One car exits
        exit_car;
        #(DELAY);

        // Test 5: Another car exits
        exit_car;
        #(DELAY);

        // Test 6: Car approaches but backs away
        btnl = 1;
        #(DELAY);

        btnl = 0;
        #(DELAY);

        // Test 7: Another car enters
        enter_car;
        #(DELAY);

        // Test 8: Reset parking lot counter
        reset_n = 0;
        #100;
        reset_n = 1;
        #(DELAY);

        $finish;

    end

    // Monitor internal signals
    initial begin
        $monitor("Time=%t | A=%b | B=%b | Enter=%b | Exit=%b | Count=%d",
                 $time,
                 uut.debounced_a,
                 uut.debounced_b,
                 uut.car_enter,
                 uut.car_exit,
                 uut.car_count);
    end

endmodule