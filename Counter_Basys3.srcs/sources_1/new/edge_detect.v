module edge_detect(
    input clk,
    input signal,
    output pulse   // single-cycle HIGH on rising edge
);
    reg prev = 0;
    always @(posedge clk) prev <= signal;
    assign pulse = signal & ~prev;
endmodule