module ml_matrix_accelerator #(
    parameter int DATA_WIDTH = 32
) (
    input  logic                   PCLK,
    input  logic                   PRESETn,
    input  logic                   PSEL,
    input  logic                   PENABLE,
    input  logic                   PWRITE,
    input  logic [7:0]             PADDR,
    input  logic [DATA_WIDTH-1:0]  PWDATA,
    output logic [DATA_WIDTH-1:0]  PRDATA,
    output logic                   PREADY,
    output logic                   PSLVERR
);

    localparam int ACC_WIDTH = 2 * DATA_WIDTH;

    typedef enum logic [1:0] {
        IDLE,
        COMPUTE
    } state_t;

    state_t state;

    logic [DATA_WIDTH-1:0] a00, a01, a10, a11;
    logic [DATA_WIDTH-1:0] b00, b01, b10, b11;
    logic [DATA_WIDTH-1:0] c00, c01, c10, c11;
    logic [ACC_WIDTH-1:0]  accumulator;
    logic [1:0]            row;
    logic [1:0]            column;
    logic                  k;
    logic                  done;

    logic [DATA_WIDTH-1:0] selected_a;
    logic [DATA_WIDTH-1:0] selected_b;
    logic [ACC_WIDTH-1:0]  product;
    logic [ACC_WIDTH-1:0]  accumulated_product;

    wire apb_access = PSEL && PENABLE;
    wire apb_write  = apb_access && PWRITE;
    wire start      = apb_write && (PADDR == 8'h00) && PWDATA[0];

    assign PREADY  = 1'b1;
    assign PSLVERR = 1'b0;

    always_comb begin
        selected_a = '0;
        case ({row, k})
            3'b00_0: selected_a = a00;
            3'b00_1: selected_a = a01;
            3'b01_0: selected_a = a10;
            3'b01_1: selected_a = a11;
            default: selected_a = '0;
        endcase

        selected_b = '0;
        case ({column, k})
            3'b00_0: selected_b = b00;
            3'b00_1: selected_b = b10;
            3'b01_0: selected_b = b01;
            3'b01_1: selected_b = b11;
            default: selected_b = '0;
        endcase

        product = selected_a * selected_b;
        accumulated_product = accumulator + product;
    end

    always_comb begin
        PRDATA = '0;
        if (PSEL && !PWRITE) begin
            case (PADDR)
                8'h04: PRDATA = {{(DATA_WIDTH-2){1'b0}}, done, state == COMPUTE};
                8'h30: PRDATA = c00;
                8'h34: PRDATA = c01;
                8'h38: PRDATA = c10;
                8'h3c: PRDATA = c11;
                default: PRDATA = '0;
            endcase
        end
    end

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            state       <= IDLE;
            accumulator <= '0;
            row         <= '0;
            column      <= '0;
            k           <= 1'b0;
            done        <= 1'b0;
            a00         <= '0;
            a01         <= '0;
            a10         <= '0;
            a11         <= '0;
            b00         <= '0;
            b01         <= '0;
            b10         <= '0;
            b11         <= '0;
            c00         <= '0;
            c01         <= '0;
            c10         <= '0;
            c11         <= '0;
        end else begin
            if (apb_write && state == IDLE && !start) begin
                case (PADDR)
                    8'h10: a00 <= PWDATA;
                    8'h14: a01 <= PWDATA;
                    8'h18: a10 <= PWDATA;
                    8'h1c: a11 <= PWDATA;
                    8'h20: b00 <= PWDATA;
                    8'h24: b01 <= PWDATA;
                    8'h28: b10 <= PWDATA;
                    8'h2c: b11 <= PWDATA;
                    default: ;
                endcase
            end

            if (start && state == IDLE) begin
                state       <= COMPUTE;
                accumulator <= '0;
                row         <= 2'd0;
                column      <= 2'd0;
                k           <= 1'b0;
                done        <= 1'b0;
            end else if (state == COMPUTE) begin
                accumulator <= accumulated_product;
                if (k == 1'b0) begin
                    k <= 1'b1;
                end else begin
                    case ({row, column})
                        4'b00_00: c00 <= accumulated_product[DATA_WIDTH-1:0];
                        4'b00_01: c01 <= accumulated_product[DATA_WIDTH-1:0];
                        4'b01_00: c10 <= accumulated_product[DATA_WIDTH-1:0];
                        4'b01_01: c11 <= accumulated_product[DATA_WIDTH-1:0];
                        default: ;
                    endcase

                    accumulator <= '0;
                    k <= 1'b0;
                    if (row == 1 && column == 1) begin
                        state <= IDLE;
                        done  <= 1'b1;
                    end else if (column == 1) begin
                        row    <= row + 1'b1;
                        column <= 2'd0;
                    end else begin
                        column <= column + 1'b1;
                    end
                end
            end
        end
    end

endmodule