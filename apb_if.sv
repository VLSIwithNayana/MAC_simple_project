interface apb_if #(parameter int DATA_WIDTH = 32) (input logic PCLK);
    logic                  PRESETn;
    logic                  PSEL;
    logic                  PENABLE;
    logic                  PWRITE;
    logic [7:0]             PADDR;
    logic [DATA_WIDTH-1:0] PWDATA;
    logic [DATA_WIDTH-1:0] PRDATA;
    logic                  PREADY;
    logic                  PSLVERR;

    task automatic master_write(
        input logic [7:0]             address,
        input logic [DATA_WIDTH-1:0] data
    );
        @(posedge PCLK);
        PSEL    <= 1'b1;
        PENABLE <= 1'b0;
        PWRITE  <= 1'b1;
        PADDR   <= address;
        PWDATA  <= data;
        @(posedge PCLK);
        PENABLE <= 1'b1;
        do @(posedge PCLK); while (!PREADY);
        PSEL    <= 1'b0;
        PENABLE <= 1'b0;
        PWRITE  <= 1'b0;
        PADDR   <= '0;
        PWDATA  <= '0;
    endtask

    task automatic master_read(
        input  logic [7:0]             address,
        output logic [DATA_WIDTH-1:0] data
    );
        @(posedge PCLK);
        PSEL    <= 1'b1;
        PENABLE <= 1'b0;
        PWRITE  <= 1'b0;
        PADDR   <= address;
        PWDATA  <= '0;
        @(posedge PCLK);
        PENABLE <= 1'b1;
        do @(posedge PCLK); while (!PREADY);
        data = PRDATA;
        PSEL    <= 1'b0;
        PENABLE <= 1'b0;
        PADDR   <= '0;
    endtask
endinterface
