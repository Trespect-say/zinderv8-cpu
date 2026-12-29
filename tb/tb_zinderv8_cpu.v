`timescale 1ns / 1ps
// Asagidaki programi calistirir, her komuttan sonra sonucu kontrol eder.
//
//   00: 10 05   LDA #05
//   02: 20 80   ADD $80
//   04: 21 81   SUB $81
//   06: 30 85   STA $85
//   08: F0      HALT
//   80: 03      veri
//   81: 01      veri
module tb_zinderv8_cpu;
    reg        clk;
    reg        reset;

    wire [7:0] address;
    wire [7:0] to_memory;
    wire [7:0] from_memory;
    wire       mem_write;
    wire       halt;
    wire [3:0] state;

    zinderv8_cpu uut (clk, reset, from_memory, address, to_memory, mem_write, halt, state);

    instruction_memory mem (clk, address, to_memory, mem_write, from_memory);

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("zinderv8_cpu.vcd");
        $dumpvars(0, tb_zinderv8_cpu);

        reset = 1;
        mem.mem[8'h00] = 8'h10;   // LDA
        mem.mem[8'h01] = 8'h05;
        mem.mem[8'h02] = 8'h20;   // ADD
        mem.mem[8'h03] = 8'h80;
        mem.mem[8'h04] = 8'h21;   // SUB
        mem.mem[8'h05] = 8'h81;
        mem.mem[8'h06] = 8'h30;   // STA
        mem.mem[8'h07] = 8'h85;
        mem.mem[8'h08] = 8'hF0;   // HALT
        mem.mem[8'h80] = 8'h03;
        mem.mem[8'h81] = 8'h01;
        mem.mem[8'h85] = 8'h00;

        @(posedge clk); #1;
        reset = 0;

        repeat (6) @(posedge clk); #1;
        if (uut.dp.AC == 8'h05) $display("LDA #05    PASS  - AC = 05 (6 clock)");
        else $display("LDA #05    FAIL  - AC = %h", uut.dp.AC);

        // DR'de adres degil veri olmali
        repeat (8) @(posedge clk); #1;
        if (uut.dp.AC == 8'h08 && uut.dp.DR == 8'h03)
            $display("ADD $80    PASS  - DR = M[80h] = 03, AC = 05 + 03 = 08 (8 clock)");
        else $display("ADD $80    FAIL  - DR = %h, AC = %h", uut.dp.DR, uut.dp.AC);

        repeat (8) @(posedge clk); #1;
        if (uut.dp.AC == 8'h07 && uut.dp.DR == 8'h01)
            $display("SUB $81    PASS  - DR = M[81h] = 01, AC = 08 - 01 = 07 (8 clock)");
        else $display("SUB $81    FAIL  - DR = %h, AC = %h", uut.dp.DR, uut.dp.AC);

        repeat (7) @(posedge clk); #1;
        if (mem.mem[8'h85] == 8'h07)
            $display("STA $85    PASS  - M[85h] = 07 (7 clock)");
        else $display("STA $85    FAIL  - M[85h] = %h", mem.mem[8'h85]);

        repeat (3) @(posedge clk); #1;
        if (halt == 1) $display("HALT       PASS  - halt = 1 (3 clock)");
        else $display("HALT       FAIL  - halt = %b", halt);

        repeat (5) @(posedge clk); #1;   // HALT'ta kalmali

        if (uut.dp.AC == 8'h07) $display("AC = 07    PASS  - 05 + 03 - 01");
        else $display("AC = %h    FAIL  - 05 + 03 - 01", uut.dp.AC);

        if (mem.mem[8'h85] == 8'h07) $display("M[85h]=07  PASS  - sonuc bellekte");
        else $display("M[85h]=%h  FAIL  - sonuc bellekte", mem.mem[8'h85]);

        if (uut.dp.PC == 8'h09) $display("PC = 09    PASS  - HALT'tan sonra PC ilerlemedi");
        else $display("PC = %h    FAIL  - HALT'tan sonra PC ilerlemedi", uut.dp.PC);

        if (halt == 1) $display("HALT = 1   PASS  - CPU HALT durumunda kaldi");
        else $display("HALT = %b   FAIL  - CPU HALT durumunda kaldi", halt);

        if (uut.dp.CR == 4'b0001) $display("CR = 0001  PASS  - {N,Z,V,C}: 08 - 01 borc yok -> C = 1");
        else $display("CR = %b  FAIL  - {N,Z,V,C}", uut.dp.CR);

        $finish(0);
    end
endmodule
