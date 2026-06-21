`timescale 1ns/1ps

module tb_rv_sc;

    reg clk;
    reg rst;

    integer cycle;

    rv_sc dut (
        .clk(clk),
        .rst(rst)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_rv_sc.vcd");
        $dumpvars(0, tb_rv_sc);

        /*
            Program:
            addi x1, x0, 5
            addi x2, x0, 10
            add  x3, x1, x2
            sw   x3, 0(x0)
            lw   x4, 0(x0)

            Expected:
            x1 = 5
            x2 = 10
            x3 = 15
            DMEM[0] = 15
            x4 = 15
        */

        dut.IMEM.RAM[0] = 32'h00500093;
        dut.IMEM.RAM[1] = 32'h00a00113;
        dut.IMEM.RAM[2] = 32'h002081b3;
        dut.IMEM.RAM[3] = 32'h00302023;
        dut.IMEM.RAM[4] = 32'h00002203;

        rst = 1'b1;
        cycle = 0;

        repeat (2) @(posedge clk);
        rst = 1'b0;

        repeat (10) begin
            @(posedge clk);
            cycle = cycle + 1;
            #1;
            $display("cycle=%0d pc=%h instr=%h", cycle, dut.pc_current, dut.instr);
        end

        if (dut.REGFILE.REG[1] !== 32'd5) begin
            $display("FAIL: x1 is wrong. x1=%h", dut.REGFILE.REG[1]);
            $finish;
        end

        if (dut.REGFILE.REG[2] !== 32'd10) begin
            $display("FAIL: x2 is wrong. x2=%h", dut.REGFILE.REG[2]);
            $finish;
        end

        if (dut.REGFILE.REG[3] !== 32'd15) begin
            $display("FAIL: x3 is wrong. x3=%h", dut.REGFILE.REG[3]);
            $finish;
        end

        if (dut.DMEM.RAM[0] !== 32'd15) begin
            $display("FAIL: DMEM[0] is wrong. DMEM[0]=%h", dut.DMEM.RAM[0]);
            $finish;
        end

        if (dut.REGFILE.REG[4] !== 32'd15) begin
            $display("FAIL: x4 is wrong. x4=%h", dut.REGFILE.REG[4]);
            $finish;
        end

        $display("PASS: tb_rv_sc");
        $finish;
    end

endmodule