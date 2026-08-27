class driver;
    virtual apb_if vif;
    mailbox #(matrix_transaction) input_mbx;
    mailbox #(bit) done_mbx;
    int unsigned number_of_tests;

    function new(virtual apb_if vif,
                 mailbox #(matrix_transaction) input_mbx,
                 mailbox #(bit) done_mbx,
                 int unsigned number_of_tests = 10);
        this.vif = vif;
        this.input_mbx = input_mbx;
        this.done_mbx = done_mbx;
        this.number_of_tests = number_of_tests;
    endfunction

    task write_matrix(matrix_transaction item);
        vif.master_write(8'h10, item.a00);
        vif.master_write(8'h14, item.a01);
        vif.master_write(8'h18, item.a10);
        vif.master_write(8'h1c, item.a11);
        vif.master_write(8'h20, item.b00);
        vif.master_write(8'h24, item.b01);
        vif.master_write(8'h28, item.b10);
        vif.master_write(8'h2c, item.b11);
    endtask

    task run_one(matrix_transaction item);
        logic [31:0] status;
        logic [31:0] result;

        write_matrix(item);
        vif.master_write(8'h00, 32'h1);
        do begin
            vif.master_read(8'h04, status);
        end while (!status[1]);

        vif.master_read(8'h30, result);
        vif.master_read(8'h34, result);
        vif.master_read(8'h38, result);
        vif.master_read(8'h3c, result);
    endtask

    task run();
        matrix_transaction item;
        bit finished;
        repeat (number_of_tests) begin
            input_mbx.get(item);
            run_one(item);
        end
        finished = 1'b1;
        done_mbx.put(finished);
    endtask
endclass
