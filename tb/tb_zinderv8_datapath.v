`timescale 1ns / 1ps
// Kontrol sinyallerini elle vererek register aktarimlarini ve ALU yolunu test eder.
module tb_zinderv8_datapath;
    reg        clk;
    reg        reset;
    reg  [2:0] bus_sel;
    reg        pc_load, pc_inc, ar_load, ir_load, dr_load;
    reg        ac_load, ac_alu_load, cr_load;
    reg  [3:0] alu_sel;
    reg  [7:0] from_memory;
    wire [7:0] address;
    wire [7:0] to_memory;

    zinderv8_datapath uut (
        .clk(clk), .reset(reset), .bus_sel(bus_sel),
        .pc_load(pc_load), .pc_inc(pc_inc), .ar_load(ar_load),
        .ir_load(ir_load), .dr_load(dr_load), .ac_load(ac_load),
        .ac_alu_load(ac_alu_load), .cr_load(cr_load), .alu_sel(alu_sel),
        .from_memory(from_memory), .address(address), .to_memory(to_memory)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("zinderv8_datapath.vcd");
        $dumpvars(0, tb_zinderv8_datapath);

        bus_sel = 0; pc_load = 0; pc_inc = 0; ar_load = 0; ir_load = 0;
        dr_load = 0; ac_load = 0; ac_alu_load = 0; cr_load = 0;
        alu_sel = 0; from_memory = 0;

        reset = 1; #10; reset = 0;
        if (uut.PC == 0 && uut.AR == 0 && uut.IR == 0 && uut.DR == 0 && uut.AC == 0 && uut.CR == 0)
             $display("RESET      PASS  - butun register'lar 0");
        else $display("RESET      FAIL  - butun register'lar 0");

        from_memory = 8'h10; bus_sel = 3'b100; pc_load = 1; #10; pc_load = 0;
        if (uut.PC == 8'h10) $display("PC <- MEM  PASS  - PC = 10");
        else $display("PC <- MEM  FAIL  - PC = 10");

        bus_sel = 3'b000; ar_load = 1; #10; ar_load = 0;
        if (uut.AR == 8'h10) $display("PC -> AR   PASS  - AR = 10");
        else $display("PC -> AR   FAIL  - AR = 10");

        from_memory = 8'h05; bus_sel = 3'b100; dr_load = 1; #10; dr_load = 0;
        if (uut.DR == 8'h05) $display("MEM -> DR  PASS  - DR = 05");
        else $display("MEM -> DR  FAIL  - DR = 05");

        bus_sel = 3'b010; ac_load = 1; #10; ac_load = 0;
        if (uut.AC == 8'h05) $display("DR -> AC   PASS  - AC = 05");
        else $display("DR -> AC   FAIL  - AC = 05");

        alu_sel = 4'b0000; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'h0A && uut.CR == 4'b0000) $display("AC + DR    PASS  - AC = 0A, NZVC = 0000");
        else $display("AC + DR    FAIL  - AC = 0A, NZVC = 0000");

        // borc yok, C = 1
        alu_sel = 4'b0001; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'h05 && uut.CR == 4'b0001) $display("AC - DR    PASS  - AC = 05, borc yok C=1");
        else $display("AC - DR    FAIL  - AC = 05, borc yok C=1");

        alu_sel = 4'b0010; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'h05 && uut.CR == 4'b0000) $display("AC AND DR  PASS  - AC = 05");
        else $display("AC AND DR  FAIL  - AC = 05");

        alu_sel = 4'b0011; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'h05 && uut.CR == 4'b0000) $display("AC OR DR   PASS  - AC = 05");
        else $display("AC OR DR   FAIL  - AC = 05");

        alu_sel = 4'b0100; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'h00 && uut.CR == 4'b0100) $display("AC XOR DR  PASS  - AC = 00, sifir Z=1");
        else $display("AC XOR DR  FAIL  - AC = 00, sifir Z=1");

        alu_sel = 4'b0101; ac_alu_load = 1; cr_load = 1; #10; ac_alu_load = 0; cr_load = 0;
        if (uut.AC == 8'hFF && uut.CR == 4'b1000) $display("NOT AC     PASS  - AC = FF, negatif N=1");
        else $display("NOT AC     FAIL  - AC = FF, negatif N=1");

        pc_inc = 1; #10; pc_inc = 0;
        if (uut.PC == 8'h11) $display("PC + 1     PASS  - PC = 11");
        else $display("PC + 1     FAIL  - PC = 11");

        from_memory = 8'hA5; bus_sel = 3'b100; ir_load = 1; #10; ir_load = 0;
        if (uut.IR == 8'hA5) $display("MEM -> IR  PASS  - IR = A5");
        else $display("MEM -> IR  FAIL  - IR = A5");

        #10;
        if (address == 8'h10 && to_memory == 8'hFF) $display("BELLEK     PASS  - address = AR (10), to_memory = AC (FF)");
        else $display("BELLEK     FAIL  - address = AR (10), to_memory = AC (FF)");

        $finish;
    end
endmodule
