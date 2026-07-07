`timescale 1ns/1ps

module tb_rv_pipe;

  reg clk;
  reg rst;

  rv_pipe dut(

            .clk(clk),
            .rst(rst)

          );

  initial
  begin

    clk = 0;

    forever
      #5 clk = ~clk;

  end

  initial
  begin

    $dumpfile("tb_rv_pipe.vcd");
    $dumpvars(0,tb_rv_pipe);

  end

  initial
  begin

    rst = 1;

    #20;

    rst = 0;

  end

  integer cycle;

  always @(posedge clk)
  begin

    cycle = cycle + 1;

    $display(
        "cycle=%0d PC=%h next=%h stall=%b flush=%b instr=%h",
        cycle,
        dut.F_pc,
        dut.F_pc_next,
        dut.stall,
        dut.flush,
        dut.F_instr
      );

  end

  initial
  begin

    cycle = 0;

    #800;

    $finish;

  end

endmodule
