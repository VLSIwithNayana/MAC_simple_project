class matrix_transaction;
    rand bit [31:0] a00, a01, a10, a11;
    rand bit [31:0] b00, b01, b10, b11;

    bit [31:0] expected_c00, expected_c01;
    bit [31:0] expected_c10, expected_c11;

    constraint small_values {
        a00 inside {[0:20]};
        a01 inside {[0:20]};
        a10 inside {[0:20]};
        a11 inside {[0:20]};
        b00 inside {[0:20]};
        b01 inside {[0:20]};
        b10 inside {[0:20]};
        b11 inside {[0:20]};
    }

    function void calculate_expected();
        expected_c00 = (a00 * b00) + (a01 * b10);
        expected_c01 = (a00 * b01) + (a01 * b11);
        expected_c10 = (a10 * b00) + (a11 * b10);
        expected_c11 = (a10 * b01) + (a11 * b11);
    endfunction
endclass

class apb_item;
    bit                  write;
    bit [7:0]            address;
    bit [31:0]           data;
    bit [31:0]           read_data;
endclass
