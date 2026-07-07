`timescale 1ns/1ps

module tb_rv_sc;

    reg clk;
    reg rst;

    integer cycle;
    integer i;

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

        for (i = 0; i < 64; i = i + 1) begin
            dut.MEMORY.RAM[i] = 32'h00000013;
        end

        dut.MEMORY.RAM[0] = 32'h00500093;
        dut.MEMORY.RAM[1] = 32'h00a00113;
        dut.MEMORY.RAM[2] = 32'h002081b3;
        dut.MEMORY.RAM[3] = 32'h00302023;
        dut.MEMORY.RAM[4] = 32'h00002203;

        rst = 1'b1;
        cycle = 0;

        repeat (2) @(posedge clk);
        rst = 1'b0;

        repeat (60) begin
            @(posedge clk);
            cycle = cycle + 1;
            #1;

            $display(
                "cycle=%0d state=%0d pc=%h instr=%h x1=%0d x2=%0d x3=%0d x4=%0d mem0=%0d",
                cycle,
                dut.CONTROLLER.FSM.state,
                dut.pc_current,
                dut.instr,
                dut.REGFILE.REG[1],
                dut.REGFILE.REG[2],
                dut.REGFILE.REG[3],
                dut.REGFILE.REG[4],
                dut.MEMORY.RAM[0]
            );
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

        if (dut.MEMORY.RAM[0] !== 32'd15) begin
            $display("FAIL: MEMORY[0] is wrong. MEMORY[0]=%h", dut.MEMORY.RAM[0]);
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