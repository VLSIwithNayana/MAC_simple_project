class scoreboard;
    mailbox #(apb_item) input_mbx;
    bit [31:0] a00, a01, a10, a11;
    bit [31:0] b00, b01, b10, b11;
    bit [31:0] expected_c00, expected_c01, expected_c10, expected_c11;
    int unsigned checks;
    int unsigned errors;

    function new(mailbox #(apb_item) input_mbx);
        this.input_mbx = input_mbx;
    endfunction

    function void calculate_expected();
        expected_c00 = (a00 * b00) + (a01 * b10);
        expected_c01 = (a00 * b01) + (a01 * b11);
        expected_c10 = (a10 * b00) + (a11 * b10);
        expected_c11 = (a10 * b01) + (a11 * b11);
    endfunction

    task run();
        apb_item item;
        forever begin
            input_mbx.get(item);
            if (item.write) begin
                case (item.address)
                    8'h10: a00 = item.data;
                    8'h14: a01 = item.data;
                    8'h18: a10 = item.data;
                    8'h1c: a11 = item.data;
                    8'h20: b00 = item.data;
                    8'h24: b01 = item.data;
                    8'h28: b10 = item.data;
                    8'h2c: b11 = item.data;
                    8'h00: if (item.data[0]) calculate_expected();
                    default: ;
                endcase
            end else begin
                case (item.address)
                    8'h30: check_result("C00", item.read_data, expected_c00);
                    8'h34: check_result("C01", item.read_data, expected_c01);
                    8'h38: check_result("C10", item.read_data, expected_c10);
                    8'h3c: check_result("C11", item.read_data, expected_c11);
                    default: ;
                endcase
            end
        end
    endtask

    task check_result(string name, bit [31:0] actual, bit [31:0] expected);
        checks++;
        if (actual !== expected) begin
            errors++;
            $error("%s mismatch: expected %0d, got %0d", name, expected, actual);
        end else begin
            $display("PASS: %s = %0d", name, actual);
        end
    endtask
endclass
