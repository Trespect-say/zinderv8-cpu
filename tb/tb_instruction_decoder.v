`timescale 1ns / 1ps
// Tanimli butun opcode'lari ve iki tanimsiz opcode'u dener.
module tb_instruction_decoder;
    reg  [7:0] opcode;
    wire       valid, uses_operand, is_memory_read, is_memory_write;
    wire       is_alu, is_branch, is_io, is_halt;
    wire [3:0] alu_sel;

    instruction_decoder uut (
        .opcode(opcode),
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

    // Cikislar tek karsilastirma icin birlestirildi:
    // valid, operand, mem_read, mem_write, alu, branch, io, halt, alu_sel
    wire [11:0] cikis = {valid, uses_operand, is_memory_read, is_memory_write,
                         is_alu, is_branch, is_io, is_halt, alu_sel};

    initial begin
        $dumpfile("instruction_decoder.vcd");
        $dumpvars(0, tb_instruction_decoder);

        opcode = 8'h10; #10;
        if (cikis == 12'b1_1_0_0_0_0_0_0_1111) $display("10 LDA #imm  PASS  - operand var, bellek yok");
        else                                   $display("10 LDA #imm  FAIL  - operand var, bellek yok");

        opcode = 8'h11; #10;
        if (cikis == 12'b1_1_1_0_0_0_0_0_1111) $display("11 LDA addr  PASS  - operand var, bellekten okuma");
        else                                   $display("11 LDA addr  FAIL  - operand var, bellekten okuma");

        opcode = 8'h20; #10;
        if (cikis == 12'b1_1_1_0_1_0_0_0_0000) $display("20 ADD addr  PASS  - bellek okuma + ALU, alu_sel = 0");
        else                                   $display("20 ADD addr  FAIL  - bellek okuma + ALU, alu_sel = 0");

        opcode = 8'h21; #10;
        if (cikis == 12'b1_1_1_0_1_0_0_0_0001) $display("21 SUB addr  PASS  - bellek okuma + ALU, alu_sel = 1");
        else                                   $display("21 SUB addr  FAIL  - bellek okuma + ALU, alu_sel = 1");

        opcode = 8'h22; #10;
        if (cikis == 12'b1_1_1_0_1_0_0_0_0010) $display("22 AND addr  PASS  - bellek okuma + ALU, alu_sel = 2");
        else                                   $display("22 AND addr  FAIL  - bellek okuma + ALU, alu_sel = 2");

        opcode = 8'h23; #10;
        if (cikis == 12'b1_1_1_0_1_0_0_0_0011) $display("23 OR addr   PASS  - bellek okuma + ALU, alu_sel = 3");
        else                                   $display("23 OR addr   FAIL  - bellek okuma + ALU, alu_sel = 3");

        opcode = 8'h24; #10;
        if (cikis == 12'b1_1_1_0_1_0_0_0_0100) $display("24 XOR addr  PASS  - bellek okuma + ALU, alu_sel = 4");
        else                                   $display("24 XOR addr  FAIL  - bellek okuma + ALU, alu_sel = 4");

        opcode = 8'h25; #10;
        if (cikis == 12'b1_0_0_0_1_0_0_0_0101) $display("25 NOT       PASS  - tek byte ALU, alu_sel = 5");
        else                                   $display("25 NOT       FAIL  - tek byte ALU, alu_sel = 5");

        opcode = 8'h26; #10;
        if (cikis == 12'b1_0_0_0_1_0_0_0_1000) $display("26 INC       PASS  - tek byte ALU, alu_sel = 8");
        else                                   $display("26 INC       FAIL  - tek byte ALU, alu_sel = 8");

        opcode = 8'h27; #10;
        if (cikis == 12'b1_0_0_0_1_0_0_0_1001) $display("27 DEC       PASS  - tek byte ALU, alu_sel = 9");
        else                                   $display("27 DEC       FAIL  - tek byte ALU, alu_sel = 9");

        opcode = 8'h30; #10;
        if (cikis == 12'b1_1_0_1_0_0_0_0_1111) $display("30 STA addr  PASS  - operand var, bellege yazma");
        else                                   $display("30 STA addr  FAIL  - operand var, bellege yazma");

        opcode = 8'h40; #10;
        if (cikis == 12'b1_1_0_0_0_1_0_0_1111) $display("40 JMP addr  PASS  - branch + operand");
        else                                   $display("40 JMP addr  FAIL  - branch + operand");

        opcode = 8'h41; #10;
        if (cikis == 12'b1_1_0_0_0_1_0_0_1111) $display("41 JZ addr   PASS  - branch + operand");
        else                                   $display("41 JZ addr   FAIL  - branch + operand");

        opcode = 8'h42; #10;
        if (cikis == 12'b1_1_0_0_0_1_0_0_1111) $display("42 JC addr   PASS  - branch + operand");
        else                                   $display("42 JC addr   FAIL  - branch + operand");

        opcode = 8'h50; #10;
        if (cikis == 12'b1_0_0_0_0_0_1_0_1111) $display("50 IN        PASS  - giris/cikis");
        else                                   $display("50 IN        FAIL  - giris/cikis");

        opcode = 8'h51; #10;
        if (cikis == 12'b1_0_0_0_0_0_1_0_1111) $display("51 OUT       PASS  - giris/cikis");
        else                                   $display("51 OUT       FAIL  - giris/cikis");

        opcode = 8'hF0; #10;
        if (cikis == 12'b1_0_0_0_0_0_0_1_1111) $display("F0 HALT      PASS  - islemci durur");
        else                                   $display("F0 HALT      FAIL  - islemci durur");

        opcode = 8'hFF; #10;
        if (cikis == 12'b0_0_0_0_0_0_0_0_1111) $display("FF GECERSIZ  PASS  - tanimsiz, valid = 0, her sey pasif");
        else                                   $display("FF GECERSIZ  FAIL  - tanimsiz, valid = 0, her sey pasif");

        opcode = 8'h00; #10;
        if (cikis == 12'b0_0_0_0_0_0_0_0_1111) $display("00 GECERSIZ  PASS  - tanimsiz, valid = 0, her sey pasif");
        else                                   $display("00 GECERSIZ  FAIL  - tanimsiz, valid = 0, her sey pasif");

        $finish;
    end
endmodule
