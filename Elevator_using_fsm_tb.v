`timescale 1ns/1ps

module tb_elevator_fsm;

    reg clk;
    reg rst_n;
    reg [3:0] request;

    wire motor_up;
    wire motor_down;
    wire door_open;

    elevator_fsm dut (
        .clk(clk),
        .rst_n(rst_n),
        .request(request),
        .motor_up(motor_up),
        .motor_down(motor_down),
        .door_open(door_open)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        request = 4'b0000;

        #20 rst_n = 1;

        #10 request = 4'b0001;
        #10 request = 4'b0000;


        #50 request = 4'b1000;
        #10 request = 4'b0000;


        #100 request = 4'b1010;
        #10 request = 4'b0000;


        #150 request = 4'b0001;
        #10 request = 4'b0000;

        #300 $finish;
    end

endmodule
