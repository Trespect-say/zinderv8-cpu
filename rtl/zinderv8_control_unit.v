`timescale 1ns / 1ps
// Kontrol birimi (FSM). Her durum bir clock surer.
//
//   1 byte komut        : FETCH_AR, FETCH_IR, DECODE, EXEC
//   LDA #imm, dallanma  : ... OPERAND_AR, OPERAND_READ, EXEC
//   bellekten okuyan    : ... OPERAND_AR, OPERAND_READ, ADDR, MEM_RD, EXEC
//   STA                 : ... OPERAND_AR, OPERAND_READ, ADDR, STA
module zinderv8_control_unit (
    input            clk,
    input            reset,

    input      [7:0] opcode,
    input            valid,
    input            uses_operand,
    input            is_memory_read,
    input            is_memory_write,
    input            is_alu,
    input            is_branch,
    input            is_io,
    input            is_halt,
    input      [3:0] alu_sel,

    input            z_flag,
    input            c_flag,

    output reg [3:0] state,

    output reg [2:0] bus_sel,
    output reg       pc_load,
    output reg       pc_inc,
    output reg       ar_load,
    output reg       ir_load,
    output reg       dr_load,
    output reg       ac_load,
    output reg       ac_alu_load,
    output reg       cr_load,
    output reg       mem_write,
    output reg [3:0] alu_control,
    output reg       io_in,
    output reg       io_out,
    output reg       halt
);

    localparam S_FETCH_AR     = 4'd0;   // AR <- PC
    localparam S_FETCH_IR     = 4'd1;   // IR <- M[AR], PC <- PC + 1
    localparam S_DECODE       = 4'd2;
    localparam S_OPERAND_AR   = 4'd3;   // AR <- PC
    localparam S_OPERAND_READ = 4'd4;   // DR <- M[AR], PC <- PC + 1
    localparam S_ADDR         = 4'd5;   // AR <- DR
    localparam S_MEM_RD       = 4'd6;   // DR <- M[AR]
    localparam S_EXEC         = 4'd7;
    localparam S_STA          = 4'd8;   // M[AR] <- AC
    localparam S_HALT         = 4'd9;

    localparam BUS_PC  = 3'b000;
    localparam BUS_DR  = 3'b010;
    localparam BUS_MEM = 3'b100;

    reg [3:0] next_state;

    always @(posedge clk) begin
        if (reset)
            state <= S_FETCH_AR;
        else
            state <= next_state;
    end

    always @(*) begin
        case (state)
            S_FETCH_AR: next_state = S_FETCH_IR;

            S_FETCH_IR: next_state = S_DECODE;

            S_DECODE: begin
                if (valid == 0 || is_halt == 1)
                    next_state = S_HALT;          // tanimsiz komutta da durur
                else if (uses_operand == 1)
                    next_state = S_OPERAND_AR;
                else
                    next_state = S_EXEC;
            end

            S_OPERAND_AR: next_state = S_OPERAND_READ;

            S_OPERAND_READ: begin
                if (is_memory_read == 1 || is_memory_write == 1)
                    next_state = S_ADDR;
                else
                    next_state = S_EXEC;
            end

            S_ADDR: begin
                if (is_memory_write == 1)
                    next_state = S_STA;
                else
                    next_state = S_MEM_RD;
            end

            S_MEM_RD:   next_state = S_EXEC;

            S_EXEC:     next_state = S_FETCH_AR;

            S_STA:      next_state = S_FETCH_AR;

            S_HALT:     next_state = S_HALT;

            default:    next_state = S_FETCH_AR;
        endcase
    end

    always @(*) begin
        bus_sel     = BUS_PC;
        pc_load     = 0;
        pc_inc      = 0;
        ar_load     = 0;
        ir_load     = 0;
        dr_load     = 0;
        ac_load     = 0;
        ac_alu_load = 0;
        cr_load     = 0;
        mem_write   = 0;
        alu_control = 4'hF;     // ALU kullanilmiyor
        io_in       = 0;
        io_out      = 0;
        halt        = 0;

        case (state)
            // AR <- PC
            S_FETCH_AR: begin
                bus_sel = BUS_PC;
                ar_load = 1;
            end

            // IR <- M[AR], PC <- PC + 1
            S_FETCH_IR: begin
                bus_sel = BUS_MEM;
                ir_load = 1;
                pc_inc  = 1;
            end

            S_DECODE: begin
            end

            // AR <- PC
            S_OPERAND_AR: begin
                bus_sel = BUS_PC;
                ar_load = 1;
            end

            // DR <- M[AR], PC <- PC + 1
            S_OPERAND_READ: begin
                bus_sel = BUS_MEM;
                dr_load = 1;
                pc_inc  = 1;
            end

            // AR <- DR
            S_ADDR: begin
                bus_sel = BUS_DR;
                ar_load = 1;
            end

            // DR <- M[AR]
            S_MEM_RD: begin
                bus_sel = BUS_MEM;
                dr_load = 1;
            end

            S_EXEC: begin
                if (is_alu == 1) begin
                    ac_alu_load = 1;
                    cr_load     = 1;
                    alu_control = alu_sel;
                end
                else if (is_branch == 1) begin
                    // JZ icin Z, JC icin C bayragina bakilir
                    if (opcode == 8'h40 ||
                       (opcode == 8'h41 && z_flag == 1) ||
                       (opcode == 8'h42 && c_flag == 1)) begin
                        bus_sel = BUS_DR;
                        pc_load = 1;
                    end
                end
                else if (is_io == 1) begin
                    if (opcode == 8'h50) io_in  = 1;
                    else                 io_out = 1;
                end
                else begin
                    // LDA: veri iki durumda da DR'de
                    bus_sel = BUS_DR;
                    ac_load = 1;
                end
            end

            // M[AR] <- AC
            S_STA: begin
                mem_write = 1;
            end

            S_HALT: begin
                halt = 1;
            end
        endcase
    end
endmodule
