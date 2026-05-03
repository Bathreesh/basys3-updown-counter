module bcd_convert(
    input [13:0] bin,
    output reg [3:0] thou, hund, tens, ones
);
    integer i;
    reg [41:0] shift;

    always @(*) begin
        shift = 0;
        shift[13:0] = bin;
        for (i = 0; i < 14; i = i + 1) begin
            if (shift[17:14] >= 5) shift[17:14] = shift[17:14] + 3;
            if (shift[21:18] >= 5) shift[21:18] = shift[21:18] + 3;
            if (shift[25:22] >= 5) shift[25:22] = shift[25:22] + 3;
            if (shift[29:26] >= 5) shift[29:26] = shift[29:26] + 3;
            shift = shift << 1;
        end
        ones  = shift[17:14];
        tens  = shift[21:18];
        hund  = shift[25:22];
        thou  = shift[29:26];
    end
endmodule