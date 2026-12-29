`timescale 1ns / 1ps
// Her ALU islemini ve tasma, borc, sifir durumlarini dener.
module tb_zinderv8_alu;
    reg  [7:0] a, b;
    reg  [3:0] alu_sel;
    wire [7:0] result;
    wire [3:0] cr;

    zinderv8_alu uut (a, b, alu_sel, result, cr);

    initial begin
        $dumpfile("zinderv8_alu.vcd");
        $dumpvars(0, tb_zinderv8_alu);

        // 8 bit tasmasi
        alu_sel = 4'b0000; a = 8'hF0; b = 8'h20; #10;
        if (result == 8'h10 && cr == 4'b0001) $display("ADD  PASS  - toplam 255'i gecti, C=1");
        else                                  $display("ADD  FAIL  - toplam 255'i gecti, C=1");

        // +127 + 1, isaretli tasma
        alu_sel = 4'b0000; a = 8'h7F; b = 8'h01; #10;
        if (result == 8'h80 && cr == 4'b1010) $display("ADD  PASS  - iki pozitif toplandi negatif cikti, V=1");
        else                                  $display("ADD  FAIL  - iki pozitif toplandi negatif cikti, V=1");

        // sifir sonuc
        alu_sel = 4'b0001; a = 8'h05; b = 8'h05; #10;
        if (result == 8'h00 && cr == 4'b0101) $display("SUB  PASS  - sonuc 0, Z=1");
        else                                  $display("SUB  FAIL  - sonuc 0, Z=1");

        // -128 - 1, isaretli tasma
        alu_sel = 4'b0001; a = 8'h80; b = 8'h01; #10;
        if (result == 8'h7F && cr == 4'b0011) $display("SUB  PASS  - negatiften cikinca pozitif cikti, V=1");
        else                                  $display("SUB  FAIL  - negatiften cikinca pozitif cikti, V=1");

        // borclu cikarma
        alu_sel = 4'b0001; a = 8'h03; b = 8'h05; #10;
        if (result == 8'hFE && cr == 4'b1000) $display("SUB  PASS  - kucukten buyuk cikti, borc var C=0");
        else                                  $display("SUB  FAIL  - kucukten buyuk cikti, borc var C=0");

        alu_sel = 4'b0010; a = 8'hF0; b = 8'h0F; #10;
        if (result == 8'h00 && cr == 4'b0100) $display("AND  PASS  - ortak 1 bit yok, Z=1");
        else                                  $display("AND  FAIL  - ortak 1 bit yok, Z=1");

        alu_sel = 4'b0011; a = 8'hF0; b = 8'h0F; #10;
        if (result == 8'hFF && cr == 4'b1000) $display("OR   PASS  - en soldaki bit 1, N=1");
        else                                  $display("OR   FAIL  - en soldaki bit 1, N=1");

        alu_sel = 4'b0100; a = 8'hFF; b = 8'h0F; #10;
        if (result == 8'hF0 && cr == 4'b1000) $display("XOR  PASS  - farkli bitler 1 oldu");
        else                                  $display("XOR  FAIL  - farkli bitler 1 oldu");

        alu_sel = 4'b0101; a = 8'h0F; b = 8'h00; #10;
        if (result == 8'hF0 && cr == 4'b1000) $display("NOT  PASS  - butun bitler ters cevrildi");
        else                                  $display("NOT  FAIL  - butun bitler ters cevrildi");

        alu_sel = 4'b0110; a = 8'h80; b = 8'h00; #10;
        if (result == 8'h00 && cr == 4'b0101) $display("SHL  PASS  - soldan dusen bit C=1");
        else                                  $display("SHL  FAIL  - soldan dusen bit C=1");

        alu_sel = 4'b0111; a = 8'h01; b = 8'h00; #10;
        if (result == 8'h00 && cr == 4'b0101) $display("SHR  PASS  - sagdan dusen bit C=1");
        else                                  $display("SHR  FAIL  - sagdan dusen bit C=1");

        alu_sel = 4'b1000; a = 8'h05; b = 8'h00; #10;
        if (result == 8'h06 && cr == 4'b0000) $display("INC  PASS  - 1 artirildi");
        else                                  $display("INC  FAIL  - 1 artirildi");

        alu_sel = 4'b1001; a = 8'h05; b = 8'h00; #10;
        if (result == 8'h04 && cr == 4'b0001) $display("DEC  PASS  - 1 azaltildi, borc yok C=1");
        else                                  $display("DEC  FAIL  - 1 azaltildi, borc yok C=1");

        $finish;
    end
endmodule
