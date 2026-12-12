module apb_master #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  wire                  PCLK,
    input  wire                  PRESETn,

    // Transaction request interface (from CPU / testbench)
    input  wire                  transfer_req,
    input  wire                  write_en,
    input  wire [ADDR_WIDTH-1:0] addr_in,
    input  wire [DATA_WIDTH-1:0] wdata_in,
    output reg  [DATA_WIDTH-1:0] rdata_out,
    output wire                  transfer_done,

    // AMBA APB Master interface
    output reg  [ADDR_WIDTH-1:0] PADDR,
    output reg                   PSEL,
    output reg                   PENABLE,
    output reg                   PWRITE,
    output reg  [DATA_WIDTH-1:0] PWDATA,
    input  wire [DATA_WIDTH-1:0] PRDATA,
    input  wire                  PREADY,
    input  wire                  PSLVERR
);

    localparam [1:0] IDLE   = 2'd0,
                     SETUP  = 2'd1,
                     ACCESS = 2'd2;

    reg [1:0] state, next_state;
    reg       error_reg;

    // State register
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (transfer_req)
                    next_state = SETUP;
            end

            SETUP: begin
                next_state = ACCESS;
            end

            ACCESS: begin
                if (PREADY) begin
                    if (transfer_req)
                        next_state = SETUP;
                    else
                        next_state = IDLE;
                end
            end

            default: next_state = IDLE;
        endcase
    end

    // APB output & capture logic
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PADDR     <= {ADDR_WIDTH{1'b0}};
            PSEL      <= 1'b0;
            PENABLE   <= 1'b0;
            PWRITE    <= 1'b0;
            PWDATA    <= {DATA_WIDTH{1'b0}};
            rdata_out <= {DATA_WIDTH{1'b0}};
            error_reg <= 1'b0;
        end else begin
            case (state)
                IDLE: begin
                    PSEL    <= 1'b0;
                    PENABLE <= 1'b0;
                    if (transfer_req) begin
                        PADDR  <= addr_in;
                        PWRITE <= write_en;
                        PWDATA <= write_en ? wdata_in : {DATA_WIDTH{1'b0}};
                        PSEL   <= 1'b1;
                    end
                end

                SETUP: begin
                    PSEL    <= 1'b1;
                    PENABLE <= 1'b1;
                end

                ACCESS: begin
                    if (PREADY) begin
                        if (!PWRITE)
                            rdata_out <= PRDATA;
                        error_reg <= PSLVERR;

                        if (transfer_req) begin
                            PADDR   <= addr_in;
                            PWRITE  <= write_en;
                            PWDATA  <= write_en ? wdata_in : {DATA_WIDTH{1'b0}};
                            PSEL    <= 1'b1;
                            PENABLE <= 1'b0;
                        end else begin
                            PSEL    <= 1'b0;
                            PENABLE <= 1'b0;
                        end
                    end
                end
            endcase
        end
    end

    assign transfer_done = (state == ACCESS) && PREADY;

endmodule