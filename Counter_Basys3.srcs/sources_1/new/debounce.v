module debounce(
    input clk,
    input btn_in,
    output reg btn_out
);
    reg [19:0] cnt = 0;
    reg btn_stable = 0;

    always @(posedge clk) begin
        if (btn_in !== btn_stable) begin
            cnt <= cnt + 1;
            if (cnt == 20'hFFFFF) begin
                btn_stable <= btn_in;
                cnt <= 0;
            end
        end else
            cnt <= 0;
    end

    always @(posedge clk)
        btn_out <= btn_stable;
endmodule