`timescale 1ns/1ps

module tb_apb_master;

    reg         PCLK;
    reg         PRESETn;
    reg         transfer_req;
    reg         write_en;
    reg  [31:0] addr_in;
    reg  [31:0] wdata_in;
    wire [31:0] rdata_out;
    wire        transfer_done;

    reg  [31:0] PADDR_s;
    reg         PSEL_s;
    reg         PENABLE_s;
    reg         PWRITE_s;
    reg  [31:0] PWDATA_s;
    wire [31:0] PADDR;
    wire        PSEL;
    wire        PENABLE;
    wire        PWRITE;
    wire [31:0] PWDATA;
    reg  [31:0] PRDATA;
    reg         PREADY;
    reg         PSLVERR;

    // Simple behavioral slave memory for standalone master testing
    reg [31:0] mem [0:15];
    integer i;

    apb_master #(
        .ADDR_WIDTH(32),
        .DATA_WIDTH(32)
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .transfer_req(transfer_req),
        .write_en(write_en),
        .addr_in(addr_in),
        .wdata_in(wdata_in),
        .rdata_out(rdata_out),
        .transfer_done(transfer_done),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    // 10ns clock (100 MHz)
    initial begin
        PCLK = 1'b0;
        forever #5 PCLK = ~PCLK;
    end

    // Simple APB slave response model with 1 wait-state on read
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            PREADY  <= 1'b0;
            PSLVERR <= 1'b0;
            PRDATA  <= 32'd0;
            for (i = 0; i < 16; i = i + 1)
                mem[i] <= 32'd0;
        end else begin
            PSLVERR <= 1'b0;
            if (PSEL && PENABLE) begin
                if (PWRITE) begin
                    mem[PADDR[5:2]] <= PWDATA;
                    PREADY <= 1'b1;
                end else begin
                    // 1-cycle wait state example
                    if (!PREADY) begin
                        PREADY <= 1'b1;
                        PRDATA <= mem[PADDR[5:2]];
                    end else begin
                        PREADY <= 1'b0;
                    end
                end
            end else begin
                PREADY <= 1'b0;
            end
        end
    end

    task do_write(input [31:0] a, input [31:0] d);
        begin
            @(posedge PCLK);
            transfer_req <= 1'b1;
            write_en     <= 1'b1;
            addr_in      <= a;
            wdata_in     <= d;
            @(posedge PCLK);
            transfer_req <= 1'b0;
            wait (transfer_done);
            @(posedge PCLK);
        end
    endtask

    task do_read(input [31:0] a);
        begin
            @(posedge PCLK);
            transfer_req <= 1'b1;
            write_en     <= 1'b0;
            addr_in      <= a;
            wdata_in     <= 32'd0;
            @(posedge PCLK);
            transfer_req <= 1'b0;
            wait (transfer_done);
            @(posedge PCLK);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_apb_master);

        PRESETn      = 1'b0;
        transfer_req = 1'b0;
        write_en     = 1'b0;
        addr_in      = 32'd0;
        wdata_in     = 32'd0;

        #22;
        PRESETn = 1'b1;

        // Write to register offsets 0x00 and 0x04
        do_write(32'h0000_0000, 32'hA5A5_1234);
        do_write(32'h0000_0004, 32'hDEAD_BEEF);

        // Read back from 0x00 and 0x04
        do_read(32'h0000_0000);
        do_read(32'h0000_0004);

        #40;
        $finish;
    end

endmodule