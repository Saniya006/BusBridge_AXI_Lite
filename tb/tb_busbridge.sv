`timescale 1ns/1ps

module tb_busbridge;

    localparam ADDR_WIDTH = 32;
    localparam DATA_WIDTH = 32;

    logic clk;
    logic resetn;

    // Write Address
    logic [31:0] s_axi_awaddr;
    logic s_axi_awvalid;
    logic s_axi_awready;

    // Write Data
    logic [31:0] s_axi_wdata;
    logic [3:0]  s_axi_wstrb;
    logic        s_axi_wvalid;
    logic        s_axi_wready;

    // Write Response
    logic [1:0] s_axi_bresp;
    logic       s_axi_bvalid;
    logic       s_axi_bready;

    // Read Address
    logic [31:0] s_axi_araddr;
    logic        s_axi_arvalid;
    logic        s_axi_arready;

    // Read Data
    logic [31:0] s_axi_rdata;
    logic [1:0]  s_axi_rresp;
    logic        s_axi_rvalid;
    logic        s_axi_rready;

    logic [31:0] read_data;

    // ============================================================
    // DUT
    // ============================================================

    axi_lite_slave dut (
        .clk(clk),
        .resetn(resetn),

        .s_axi_awaddr(s_axi_awaddr),
        .s_axi_awvalid(s_axi_awvalid),
        .s_axi_awready(s_axi_awready),

        .s_axi_wdata(s_axi_wdata),
        .s_axi_wstrb(s_axi_wstrb),
        .s_axi_wvalid(s_axi_wvalid),
        .s_axi_wready(s_axi_wready),

        .s_axi_bresp(s_axi_bresp),
        .s_axi_bvalid(s_axi_bvalid),
        .s_axi_bready(s_axi_bready),

        .s_axi_araddr(s_axi_araddr),
        .s_axi_arvalid(s_axi_arvalid),
        .s_axi_arready(s_axi_arready),

        .s_axi_rdata(s_axi_rdata),
        .s_axi_rresp(s_axi_rresp),
        .s_axi_rvalid(s_axi_rvalid),
        .s_axi_rready(s_axi_rready)
    );

    // ============================================================
    // CLOCK
    // ============================================================

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // ============================================================
    // WRITE TASK
    // ============================================================

    task automatic axi_write(
        input [31:0] address,
        input [31:0] data
    );

        integer count;

        begin

            $display("");
            $display("[WRITE] Address = %08h", address);
            $display("[WRITE] Data    = %08h", data);

            // --------------------------------------------
            // Present address
            // --------------------------------------------

            @(negedge clk);

            s_axi_awaddr  = address;
            s_axi_awvalid = 1'b1;

            count = 0;

            while (!s_axi_awready && count < 20) begin
                @(posedge clk);
                count = count + 1;
            end

            if (!s_axi_awready) begin
                $display("[ERROR] AWREADY timeout");
                $finish;
            end

            @(negedge clk);

            s_axi_awvalid = 1'b0;

            $display("[WRITE] Address accepted");

            // --------------------------------------------
            // Present data
            // --------------------------------------------

            s_axi_wdata  = data;
            s_axi_wstrb  = 4'b1111;
            s_axi_wvalid = 1'b1;

            count = 0;

            while (!s_axi_wready && count < 20) begin
                @(posedge clk);
                count = count + 1;
            end

            if (!s_axi_wready) begin
                $display("[ERROR] WREADY timeout");
                $finish;
            end

            @(negedge clk);

            s_axi_wvalid = 1'b0;
            s_axi_wstrb  = 4'b0000;

            $display("[WRITE] Data accepted");

            // --------------------------------------------
            // Response
            // --------------------------------------------

            count = 0;

            while (!s_axi_bvalid && count < 20) begin
                @(posedge clk);
                count = count + 1;
            end

            if (!s_axi_bvalid) begin
                $display("[ERROR] BVALID timeout");
                $finish;
            end

            $display("[WRITE] BRESP = %02b", s_axi_bresp);

            @(negedge clk);

            s_axi_bready = 1'b1;

            @(posedge clk);

            @(negedge clk);

            s_axi_bready = 1'b0;

            $display("[WRITE] Complete");

        end

    endtask

    // ============================================================
    // READ TASK
    // ============================================================

    task automatic axi_read(
        input [31:0] address,
        output [31:0] data
    );

        integer count;

        begin

            $display("");
            $display("[READ] Address = %08h", address);

            // --------------------------------------------
            // Read address
            // --------------------------------------------

            @(negedge clk);

            s_axi_araddr  = address;
            s_axi_arvalid = 1'b1;

            count = 0;

            while (!s_axi_arready && count < 20) begin
                @(posedge clk);
                count = count + 1;
            end

            if (!s_axi_arready) begin
                $display("[ERROR] ARREADY timeout");
                $finish;
            end

            @(negedge clk);

            s_axi_arvalid = 1'b0;

            $display("[READ] Address accepted");

            // --------------------------------------------
            // Read response
            // --------------------------------------------

            s_axi_rready = 1'b1;

            count = 0;

            while (!s_axi_rvalid && count < 20) begin
                @(posedge clk);
                count = count + 1;
            end

            if (!s_axi_rvalid) begin
                $display("[ERROR] RVALID timeout");
                $finish;
            end

            data = s_axi_rdata;

            $display("[READ] Data = %08h", data);
            $display("[READ] RRESP = %02b", s_axi_rresp);

            @(negedge clk);

            s_axi_rready = 1'b0;

            $display("[READ] Complete");

        end

    endtask

    // ============================================================
    // MAIN TEST
    // ============================================================

    initial begin

        // Initialize
        resetn = 1'b0;

        s_axi_awaddr  = 0;
        s_axi_awvalid = 0;

        s_axi_wdata   = 0;
        s_axi_wstrb   = 0;
        s_axi_wvalid  = 0;

        s_axi_bready  = 0;

        s_axi_araddr  = 0;
        s_axi_arvalid = 0;

        s_axi_rready  = 0;

        // Waveform
        $dumpfile("sim/waveform.vcd");
        $dumpvars(0, tb_busbridge);

        $display("");
        $display("========================================");
        $display("       BusBridge AXI-Lite Test");
        $display("========================================");

        // Reset
        repeat (4)
            @(posedge clk);

        resetn = 1'b1;

        $display("");
        $display("[TEST] Reset released");

        // ========================================================
        // TEST 1: CONTROL
        // ========================================================

        axi_write(
            32'h0000_0000,
            32'h0000_0003
        );

        axi_read(
            32'h0000_0000,
            read_data
        );

        if (read_data == 32'h0000_0003)
            $display("[PASS] CONTROL read/write");
        else
            $display("[FAIL] CONTROL");

        // ========================================================
        // TEST 2: DATA
        // ========================================================

        axi_write(
            32'h0000_0008,
            32'h1234_5678
        );

        axi_read(
            32'h0000_0008,
            read_data
        );

        if (read_data == 32'h1234_5678)
            $display("[PASS] DATA read/write");
        else
            $display("[FAIL] DATA");

        // ========================================================
        // TEST 3: STATUS
        // ========================================================

        axi_read(
            32'h0000_0004,
            read_data
        );

        if (read_data == 32'h0000_0000)
            $display("[PASS] STATUS reset value");
        else
            $display("[FAIL] STATUS");

        // ========================================================
        // TEST 4: INVALID ADDRESS
        // ========================================================

        axi_read(
            32'h0000_0010,
            read_data
        );

        if (s_axi_rresp == 2'b10)
            $display("[PASS] Invalid address SLVERR");
        else
            $display("[FAIL] Invalid address");

        // ========================================================
        // COMPLETE
        // ========================================================

        $display("");
        $display("========================================");
        $display("       ALL TESTS COMPLETED");
        $display("========================================");
        $display("");

        #20;

        $finish;

    end

endmodule

