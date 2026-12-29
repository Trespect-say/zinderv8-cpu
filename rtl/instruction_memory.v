`timescale 1ns / 1ps
// 256 x 8 bellek. Yazma senkron, okuma asenkron.
module instruction_memory (
    input            clk,
    input      [7:0] address,
    input      [7:0] data_in,
    input            write_enable,
    output     [7:0] data_out
);
    reg [7:0] mem [0:255];

    always @(posedge clk) begin
        if (write_enable)
            mem[address] <= data_in;
    end

    assign data_out = mem[address];
endmodule
