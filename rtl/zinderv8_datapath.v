`timescale 1ns / 1ps
// Register'lar, ortak BUS ve ALU baglantisi.
// bus_sel: 000 PC, 001 AR, 010 DR, 011 AC, 100 bellek
module zinderv8_datapath (
    input        clk,
    input        reset,
    input  [2:0] bus_sel,
    input        pc_load,
    input        pc_inc,
    input        ar_load,
    input        ir_load,
    input        dr_load,
    input        ac_load,
    input        ac_alu_load,
    input        cr_load,
    input  [3:0] alu_sel,
    input  [7:0] from_memory,
    output [7:0] address,
    output [7:0] to_memory,
    output [7:0] ir_out,
    output [3:0] cr_out
);
    reg [7:0] PC;   // program sayaci
    reg [7:0] AR;   // adres
    reg [7:0] IR;   // komut
    reg [7:0] DR;   // veri
    reg [7:0] AC;   // akumulator
    reg [3:0] CR;   // {N, Z, V, C}

    reg [7:0] BUS;
    always @(*) begin
        case (bus_sel)
            3'b000:  BUS = PC;
            3'b001:  BUS = AR;
            3'b010:  BUS = DR;
            3'b011:  BUS = AC;
            3'b100:  BUS = from_memory;
            default: BUS = 0;
        endcase
    end

    wire [7:0] alu_result;
    wire [3:0] alu_cr;
    zinderv8_alu alu (AC, DR, alu_sel, alu_result, alu_cr);

    always @(posedge clk) begin
        if (reset) begin
            PC <= 0;  AR <= 0;  IR <= 0;
            DR <= 0;  AC <= 0;  CR <= 0;
        end
        else begin
            if (pc_load)     PC <= BUS;
            if (pc_inc)      PC <= PC + 1;
            if (ar_load)     AR <= BUS;
            if (ir_load)     IR <= BUS;
            if (dr_load)     DR <= BUS;
            if (ac_load)     AC <= BUS;
            if (ac_alu_load) AC <= alu_result;
            if (cr_load)     CR <= alu_cr;
        end
    end

    assign address   = AR;
    assign to_memory = AC;

    assign ir_out = IR;
    assign cr_out = CR;
endmodule
