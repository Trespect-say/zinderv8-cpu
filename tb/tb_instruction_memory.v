`timescale 1ns / 1ps
// Bellege kisa bir program yazar, geri okuyup karsilastirir.
module tb_instruction_memory;
    reg        clk;
    reg  [7:0] address;
    reg  [7:0] data_in;
    reg        write_enable;
    wire [7:0] data_out;

    instruction_memory uut (clk, address, data_in, write_enable, data_out);

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);

        write_enable = 1;
        address = 8'h00; data_in = 8'h10; #10;   // LDA
        address = 8'h01; data_in = 8'h05; #10;
        address = 8'h02; data_in = 8'h20; #10;   // ADD
        address = 8'h03; data_in = 8'h80; #10;
        address = 8'h04; data_in = 8'h30; #10;   // STA
        address = 8'h05; data_in = 8'h85; #10;
        address = 8'h06; data_in = 8'hF0; #10;   // HALT
        address = 8'h80; data_in = 8'h03; #10;
        write_enable = 0;

        address = 8'h00; #10;
        if (data_out == 8'h10) $display("00h = %h  PASS  - LDA opcode", data_out);
        else $display("00h = %h  FAIL  - LDA opcode", data_out);

        address = 8'h01; #10;
        if (data_out == 8'h05) $display("01h = %h  PASS  - LDA operand (#05)", data_out);
        else $display("01h = %h  FAIL  - LDA operand (#05)", data_out);

        address = 8'h02; #10;
        if (data_out == 8'h20) $display("02h = %h  PASS  - ADD opcode", data_out);
        else $display("02h = %h  FAIL  - ADD opcode", data_out);

        address = 8'h03; #10;
        if (data_out == 8'h80) $display("03h = %h  PASS  - ADD adresi ($80)", data_out);
        else $display("03h = %h  FAIL  - ADD adresi ($80)", data_out);

        address = 8'h04; #10;
        if (data_out == 8'h30) $display("04h = %h  PASS  - STA opcode", data_out);
        else $display("04h = %h  FAIL  - STA opcode", data_out);

        address = 8'h05; #10;
        if (data_out == 8'h85) $display("05h = %h  PASS  - STA adresi ($85)", data_out);
        else $display("05h = %h  FAIL  - STA adresi ($85)", data_out);

        address = 8'h06; #10;
        if (data_out == 8'hF0) $display("06h = %h  PASS  - HALT", data_out);
        else $display("06h = %h  FAIL  - HALT", data_out);

        address = 8'h80; #10;
        if (data_out == 8'h03) $display("80h = %h  PASS  - veri (03)", data_out);
        else $display("80h = %h  FAIL  - veri (03)", data_out);

        // Okuma clock beklememeli
        address = 8'h00; #1;
        if (data_out == 8'h10) $display("ADRES     PASS  - 80h -> 00h, data_out hemen 10 oldu");
        else $display("ADRES     FAIL  - 80h -> 00h, data_out hemen 10 oldu");

        // write_enable = 0 iken icerik degismemeli
        address = 8'h00; data_in = 8'hAA; write_enable = 0; #10;
        if (data_out == 8'h10) $display("KORUMA    PASS  - write_enable = 0, 00h degismedi");
        else $display("KORUMA    FAIL  - write_enable = 0, 00h degismedi");

        address = 8'h85; data_in = 8'h05 + 8'h03; write_enable = 1; #10; write_enable = 0;
        if (data_out == 8'h08) $display("85h = %h  PASS  - sonuc (05 + 03 = 08)", data_out);
        else $display("85h = %h  FAIL  - sonuc (05 + 03 = 08)", data_out);

        $finish(0);
    end
endmodule
