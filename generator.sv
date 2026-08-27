class generator;
    mailbox #(matrix_transaction) output_mbx;
    int unsigned number_of_tests;

    function new(mailbox #(matrix_transaction) output_mbx,
                 int unsigned number_of_tests = 10);
        this.output_mbx = output_mbx;
        this.number_of_tests = number_of_tests;
    endfunction

    task run();
        matrix_transaction item;
        repeat (number_of_tests) begin
            item = new();
            if (!item.randomize()) begin
                $fatal(1, "Matrix transaction randomization failed");
            end
            item.calculate_expected();
            output_mbx.put(item);
        end
    endtask
endclass
