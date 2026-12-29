`timescale 1ns / 1ps
// Komut cozucu (kombinasyonel).
// Opcode'dan komutun turunu ve ALU islem kodunu uretir.
// ALU kullanilmayan komutlarda alu_sel = F.
module instruction_decoder (
    input      [7:0] opcode,

    output reg       valid,
    output reg       uses_operand,
    output reg       is_memory_read,
    output reg       is_memory_write,
    output reg       is_alu,
    output reg       is_branch,
    output reg       is_io,
    output reg       is_halt,
    output reg [3:0] alu_sel
);

    always @(*) begin
        // Varsayilan degerler
        valid           = 0;
        uses_operand    = 0;
        is_memory_read  = 0;
        is_memory_write = 0;
        is_alu          = 0;
        is_branch       = 0;
        is_io           = 0;
        is_halt         = 0;
        alu_sel         = 4'hF;

        case (opcode)
            8'h10: begin            // LDA #imm
                valid = 1; uses_operand = 1;
            end
            8'h11: begin            // LDA addr
                valid = 1; uses_operand = 1; is_memory_read = 1;
            end

            8'h20: begin            // ADD addr
                valid = 1; uses_operand = 1; is_memory_read = 1; is_alu = 1; alu_sel = 4'h0;
            end
            8'h21: begin            // SUB addr
                valid = 1; uses_operand = 1; is_memory_read = 1; is_alu = 1; alu_sel = 4'h1;
            end
            8'h22: begin            // AND addr
                valid = 1; uses_operand = 1; is_memory_read = 1; is_alu = 1; alu_sel = 4'h2;
            end
            8'h23: begin            // OR addr
                valid = 1; uses_operand = 1; is_memory_read = 1; is_alu = 1; alu_sel = 4'h3;
            end
            8'h24: begin            // XOR addr
                valid = 1; uses_operand = 1; is_memory_read = 1; is_alu = 1; alu_sel = 4'h4;
            end

            8'h25: begin            // NOT
                valid = 1; is_alu = 1; alu_sel = 4'h5;
            end
            8'h26: begin            // INC
                valid = 1; is_alu = 1; alu_sel = 4'h8;
            end
            8'h27: begin            // DEC
                valid = 1; is_alu = 1; alu_sel = 4'h9;
            end

            8'h30: begin            // STA addr
                valid = 1; uses_operand = 1; is_memory_write = 1;
            end

            // Dallanma kararini kontrol birimi verir.
            8'h40: begin            // JMP addr
                valid = 1; uses_operand = 1; is_branch = 1;
            end
            8'h41: begin            // JZ addr
                valid = 1; uses_operand = 1; is_branch = 1;
            end
            8'h42: begin            // JC addr
                valid = 1; uses_operand = 1; is_branch = 1;
            end

            8'h50: begin            // IN
                valid = 1; is_io = 1;
            end
            8'h51: begin            // OUT
                valid = 1; is_io = 1;
            end

            8'hF0: begin            // HALT
                valid = 1; is_halt = 1;
            end

            default: begin
            end
        endcase
    end
endmodule
