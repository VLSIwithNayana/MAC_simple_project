`timescale 1ns/1ps

`include "apb_if.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"
`include "test.sv"

module tb_top;
    localparam int DATA_WIDTH = 32;

    logic PCLK;
    apb_if #(DATA_WIDTH) apb(PCLK);

    ml_matrix_accelerator #(.DATA_WIDTH(DATA_WIDTH)) dut (
        .PCLK    (PCLK),
        .PRESETn (apb.PRESETn),
        .PSEL    (apb.PSEL),
        .PENABLE (apb.PENABLE),
        .PWRITE  (apb.PWRITE),
        .PADDR   (apb.PADDR),
        .PWDATA  (apb.PWDATA),
        .PRDATA  (apb.PRDATA),
        .PREADY  (apb.PREADY),
        .PSLVERR (apb.PSLVERR)
    );

    initial PCLK = 1'b0;
    always #5 PCLK = ~PCLK;

    initial begin
        apb.PRESETn = 1'b0;
        apb.PSEL    = 1'b0;
        apb.PENABLE = 1'b0;
        apb.PWRITE  = 1'b0;
        apb.PADDR   = '0;
        apb.PWDATA  = '0;
        repeat (2) @(posedge PCLK);
        apb.PRESETn = 1'b1;

        begin
            matrix_test test;
            test = new(apb, 10);
            test.run();
        end
        $display("Verification completed successfully");
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "Testbench timeout");
    end
endmodule
