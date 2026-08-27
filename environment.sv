class environment;
    mailbox #(matrix_transaction) generator_to_driver;
    mailbox #(bit) driver_done;
    mailbox #(apb_item) monitor_to_scoreboard;

    generator gen;
    driver drv;
    monitor mon;
    scoreboard sb;

    function new(virtual apb_if vif, int unsigned number_of_tests = 10);
        generator_to_driver = new();
        driver_done = new();
        monitor_to_scoreboard = new();
        gen = new(generator_to_driver, number_of_tests);
        drv = new(vif, generator_to_driver, driver_done, number_of_tests);
        mon = new(vif, monitor_to_scoreboard);
        sb = new(monitor_to_scoreboard);
    endfunction

    task run();
        bit finished;
        fork
            mon.run();
            sb.run();
            drv.run();
        join_none
        gen.run();
        driver_done.get(finished);
        repeat (4) @(drv.vif.PCLK);
        $display("Checks: %0d, Errors: %0d", sb.checks, sb.errors);
        if (sb.errors != 0) begin
            $fatal(1, "Matrix accelerator verification failed");
        end
    endtask
endclass
