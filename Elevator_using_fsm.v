`timescale 1ns/1ps

module elevator_fsm (
    input wire clk,
    input wire rst_n,
    input wire [3:0] request,
    input wire emergency_stop,
    output reg motor_up,
    output reg motor_down,
    output reg door_open,
    output [1:0] floor_display
);

    parameter IDLE       = 3'b000;
    parameter MOVE_UP    = 3'b001;
    parameter MOVE_DOWN  = 3'b010;
    parameter DOOR_OPEN  = 3'b011;
    parameter DOOR_CLOSE = 3'b100;
    parameter EMERGENCY  = 3'b101;

    reg [2:0] current_state, next_state;
    reg [1:0] current_floor;
    reg [3:0] request_reg;
    reg [3:0] door_timer;

    wire timer_done;
    assign timer_done = (door_timer == 4'd10);

    assign floor_display = current_floor;

    wire req_here;
    wire req_above;
    wire req_below;

    assign req_here  = request_reg[current_floor];
    assign req_above = |(request_reg >> (current_floor + 1));
    assign req_below = |(request_reg & ((1 << current_floor) - 1));


    always @(posedge clk) begin
        if (!rst_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end


    always @(posedge clk) begin
        if (!rst_n)
            request_reg <= 4'b0000;
        else begin
            request_reg <= request_reg | request;

            if (current_state == DOOR_OPEN)
                request_reg[current_floor] <= 1'b0;
        end
    end


    always @(posedge clk) begin
        if (!rst_n)
            current_floor <= 0;
        else begin
            if (current_state == MOVE_UP)
                current_floor <= current_floor + 1;
            else if (current_state == MOVE_DOWN)
                current_floor <= current_floor - 1;
        end
    end


    always @(posedge clk) begin
        if (!rst_n)
            door_timer <= 0;
        else if (current_state == DOOR_OPEN)
            door_timer <= door_timer + 1;
        else
            door_timer <= 0;
    end


    always @(*) begin
        case (current_state)

            IDLE: begin
                if (emergency_stop)
                    next_state = EMERGENCY;
                else if (req_here)
                    next_state = DOOR_OPEN;
                else if (req_above)
                    next_state = MOVE_UP;
                else if (req_below)
                    next_state = MOVE_DOWN;
                else
                    next_state = IDLE;
            end

            MOVE_UP: begin
                if (emergency_stop)
                    next_state = EMERGENCY;
                else if (req_here)
                    next_state = DOOR_OPEN;
                else if (req_above)
                    next_state = MOVE_UP;
                else if (req_below)
                    next_state = MOVE_DOWN;
                else
                    next_state = IDLE;
            end

            MOVE_DOWN: begin
                if (emergency_stop)
                    next_state = EMERGENCY;
                else if (req_here)
                    next_state = DOOR_OPEN;
                else if (req_below)
                    next_state = MOVE_DOWN;
                else if (req_above)
                    next_state = MOVE_UP;
                else
                    next_state = IDLE;
            end

            DOOR_OPEN: begin
                if (emergency_stop)
                    next_state = EMERGENCY;
                else if (timer_done)
                    next_state = DOOR_CLOSE;
                else
                    next_state = DOOR_OPEN;
            end

            DOOR_CLOSE: begin
                if (emergency_stop)
                    next_state = EMERGENCY;
                else if (req_above)
                    next_state = MOVE_UP;
                else if (req_below)
                    next_state = MOVE_DOWN;
                else
                    next_state = IDLE;
            end

            EMERGENCY: begin
                if (!emergency_stop)
                    next_state = IDLE;
                else
                    next_state = EMERGENCY;
            end

            default: next_state = IDLE;

        endcase
    end


    always @(*) begin
        motor_up   = 0;
        motor_down = 0;
        door_open  = 0;

        case (current_state)
            MOVE_UP:    motor_up   = 1;
            MOVE_DOWN:  motor_down = 1;
            DOOR_OPEN:  door_open  = 1;
            EMERGENCY:  door_open  = 1;
        endcase
    end

endmodule

