module top(
    input clk,        // W5 - 100MHz
    input btn_up,     // T18 - BTNU
    input btn_down,   // U17 - BTND
    output [3:0] an,
    output [6:0] seg
);
    // Clock divider
    reg [16:0] cnt_disp = 0;
    reg clk_display = 0;
    always @(posedge clk) begin
        if (cnt_disp == 49_999) begin cnt_disp <= 0; clk_display <= ~clk_display; end
        else cnt_disp <= cnt_disp + 1;
    end

    // Debounce buttons
    wire db_up, db_down;
    debounce d0(.clk(clk), .btn_in(btn_up),   .btn_out(db_up));
    debounce d1(.clk(clk), .btn_in(btn_down),  .btn_out(db_down));

    // Edge detect (one pulse per press)
    wire pulse_up, pulse_down;
    edge_detect e0(.clk(clk), .signal(db_up),   .pulse(pulse_up));
    edge_detect e1(.clk(clk), .signal(db_down),  .pulse(pulse_down));

    // Counter (0 to 9999, wraps)
    reg [13:0] count = 0;
    always @(posedge clk) begin
        if (pulse_up) begin
            if (count == 9999) count <= 0;
            else count <= count + 1;
        end else if (pulse_down) begin
            if (count == 0) count <= 9999;
            else count <= count - 1;
        end
    end

    // BCD conversion
    wire [3:0] thou, hund, tens, ones;
    bcd_convert bcd(.bin(count), .thou(thou), .hund(hund), .tens(tens), .ones(ones));

    // Display
    seg7_controller display(
        .clk_display(clk_display),
        .thou(thou), .hund(hund), .tens(tens), .ones(ones),
        .an(an), .seg(seg)
    );
endmodule