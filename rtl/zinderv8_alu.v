`timescale 1ns / 1ps
// 8 bit ALU (kombinasyonel).
// cr = {N, Z, V, C}. Cikarmada C = 1 borc olmadigini gosterir.
module zinderv8_alu (a, b, alu_sel, result, cr);
    input  [7:0] a;
    input  [7:0] b;
    input  [3:0] alu_sel;
    output [7:0] result;
    output [3:0] cr;

    reg [7:0] result;
    reg N, Z, V, C;

    always @(*) begin
        result = 0;
        N = 0;
        Z = 0;
        V = 0;
        C = 0;

        case (alu_sel)
            4'b0000: begin               // ADD
                result = a + b;
                if (a + b > 255) C = 1;
                if (a[7] == 0 && b[7] == 0 && result[7] == 1) V = 1;  // iki pozitifin toplami negatif
                if (a[7] == 1 && b[7] == 1 && result[7] == 0) V = 1;  // iki negatifin toplami pozitif
            end

            4'b0001: begin               // SUB
                result = a - b;
                if (a >= b) C = 1;       // borc yok
                if (a[7] == 0 && b[7] == 1 && result[7] == 1) V = 1;
                if (a[7] == 1 && b[7] == 0 && result[7] == 0) V = 1;
            end

            4'b0010: result = a & b;     // AND
            4'b0011: result = a | b;     // OR
            4'b0100: result = a ^ b;     // XOR
            4'b0101: result = ~a;        // NOT

            4'b0110: begin               // SHL
                result = a << 1;
                C = a[7];
            end

            4'b0111: begin               // SHR
                result = a >> 1;
                C = a[0];
            end

            4'b1000: begin               // INC
                result = a + 1;
                if (a == 8'hFF) C = 1;
                if (a == 8'h7F) V = 1;
            end

            4'b1001: begin               // DEC
                result = a - 1;
                if (a != 8'h00) C = 1;   // borc yok
                if (a == 8'h80) V = 1;
            end

            default: result = 0;
        endcase

        if (result[7] == 1) N = 1;
        if (result == 0)    Z = 1;
    end

    assign cr = {N, Z, V, C};
endmodule
