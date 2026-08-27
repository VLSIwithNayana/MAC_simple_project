class matrix_test;
    environment env;
    int unsigned number_of_tests;

    function new(virtual apb_if vif, int unsigned number_of_tests = 10);
        this.number_of_tests = number_of_tests;
        env = new(vif, number_of_tests);
    endfunction

    task run();
        env.run();
    endtask
endclass
