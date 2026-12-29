`timescale 1ns / 1ps
// zindeRV8 ust modulu: komut cozucu, kontrol birimi ve datapath.
// Bellek disaridan baglanir.
module zinderv8_cpu (
    input        clk,
    input        reset,
    input  [7:0] from_memory,
    output [7:0] address,
    output [7:0] to_memory,
    output       mem_write,
    output       halt,
    output [3:0] state          // test icin disari verildi
);

    wire [7:0] ir;
    wire [3:0] cr;

    wire       valid, uses_operand, is_memory_read, is_memory_write;
    wire       is_alu, is_branch, is_io, is_halt;
    wire [3:0] alu_sel;

    wire [2:0] bus_sel;
    wire       pc_load, pc_inc, ar_load, ir_load, dr_load;
    wire       ac_load, ac_alu_load, cr_load;
    wire [3:0] alu_control;
    wire       io_in, io_out;

    instruction_decoder dec (
        .opcode(ir),
        .valid(valid),
        .uses_operand(uses_operand),
        .is_memory_read(is_memory_read),
        .is_memory_write(is_memory_write),
        .is_alu(is_alu),
        .is_branch(is_branch),
        .is_io(is_io),
        .is_halt(is_halt),
        .alu_sel(alu_sel)
    );

    zinderv8_control_unit cu (
        .clk(clk),
        .reset(reset),
        .opcode(ir),
        .valid(valid),
        .uses_operand(uses_operand),
        .is_memory_read(is_memory_read),
        .is_memory_write(is_memory_write),
        .is_alu(is_alu),
        .is_branch(is_branch),
        .is_io(is_io),
        .is_halt(is_halt),
        .alu_sel(alu_sel),
        .z_flag(cr[2]),          // cr = {N, Z, V, C}
        .c_flag(cr[0]),
        .state(state),
        .bus_sel(bus_sel),
        .pc_load(pc_load),
        .pc_inc(pc_inc),
        .ar_load(ar_load),
        .ir_load(ir_load),
        .dr_load(dr_load),
        .ac_load(ac_load),
        .ac_alu_load(ac_alu_load),
        .cr_load(cr_load),
        .mem_write(mem_write),
        .alu_control(alu_control),
        .io_in(io_in),
        .io_out(io_out),
        .halt(halt)
    );

    zinderv8_datapath dp (
        .clk(clk),
        .reset(reset),
        .bus_sel(bus_sel),
        .pc_load(pc_load),
        .pc_inc(pc_inc),
        .ar_load(ar_load),
        .ir_load(ir_load),
        .dr_load(dr_load),
        .ac_load(ac_load),
        .ac_alu_load(ac_alu_load),
        .cr_load(cr_load),
        .alu_sel(alu_control),
        .from_memory(from_memory),
        .address(address),
        .to_memory(to_memory),
        .ir_out(ir),
        .cr_out(cr)
    );
endmodule
