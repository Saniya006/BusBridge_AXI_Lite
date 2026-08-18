module axi_lite_slave #(
    parameter ADDR_WIDTH = 32,
    parameter DATA_WIDTH = 32
)(
    input  logic                     clk,
    input  logic                     resetn,

    // AXI4-Lite Write Address Channel
    input  logic [ADDR_WIDTH-1:0]     s_axi_awaddr,
    input  logic                     s_axi_awvalid,
    output logic                     s_axi_awready,

    // AXI4-Lite Write Data Channel
    input  logic [DATA_WIDTH-1:0]     s_axi_wdata,
    input  logic [DATA_WIDTH/8-1:0]   s_axi_wstrb,
    input  logic                     s_axi_wvalid,
    output logic                     s_axi_wready,

    // AXI4-Lite Write Response Channel
    output logic [1:0]               s_axi_bresp,
    output logic                     s_axi_bvalid,
    input  logic                     s_axi_bready,

    // AXI4-Lite Read Address Channel
    input  logic [ADDR_WIDTH-1:0]     s_axi_araddr,
    input logic                     s_axi_arvalid,
    output logic                     s_axi_arready,

    // AXI4-Lite Read Data Channel
    output logic [DATA_WIDTH-1:0]     s_axi_rdata,
    output logic [1:0]               s_axi_rresp,
    output logic                     s_axi_rvalid,
    input logic                     s_axi_rready
);

    // ============================================================
    // Memory-mapped registers
    // ============================================================

    logic [DATA_WIDTH-1:0] control_reg;
    logic [DATA_WIDTH-1:0] status_reg;
    logic [DATA_WIDTH-1:0] data_reg;

    // Captured write address
    logic [ADDR_WIDTH-1:0] awaddr_reg;
    logic                  awaddr_valid;

    // ============================================================
    // Register addresses
    // ============================================================

    localparam [ADDR_WIDTH-1:0] ADDR_CONTROL = 32'h0000_0000;
    localparam [ADDR_WIDTH-1:0] ADDR_STATUS  = 32'h0000_0004;
    localparam [ADDR_WIDTH-1:0] ADDR_DATA    = 32'h0000_0008;

    // ============================================================
    // AXI ready signals
    // ============================================================

    assign s_axi_awready = !awaddr_valid && !s_axi_bvalid;

    assign s_axi_wready  = awaddr_valid && !s_axi_bvalid;

    assign s_axi_arready = !s_axi_rvalid;

    // ============================================================
    // Main sequential logic
    // ============================================================

    always_ff @(posedge clk or negedge resetn) begin

        if (!resetn) begin

            // Reset registers
            control_reg  <= '0;
            status_reg   <= '0;
            data_reg     <= '0;

            // Reset write-address storage
            awaddr_reg   <= '0;
            awaddr_valid <= 1'b0;

            // Reset write response
            s_axi_bvalid <= 1'b0;
            s_axi_bresp  <= 2'b00;

            // Reset read response
            s_axi_rvalid <= 1'b0;
            s_axi_rdata  <= '0;
            s_axi_rresp  <= 2'b00;

        end
        else begin

            // ====================================================
            // Capture AXI write address
            // ====================================================

            if (s_axi_awvalid && s_axi_awready) begin

                awaddr_reg   <= s_axi_awaddr;
                awaddr_valid <= 1'b1;

            end

            // ====================================================
            // AXI write data
            // ====================================================

            if (s_axi_wvalid && s_axi_wready) begin

                case (awaddr_reg)

                    // ------------------------------------------------
                    // CONTROL REGISTER : 0x00
                    // ------------------------------------------------

                    ADDR_CONTROL: begin

                        if (s_axi_wstrb[0])
                            control_reg[7:0] <= s_axi_wdata[7:0];

                        if (s_axi_wstrb[1])
                            control_reg[15:8] <= s_axi_wdata[15:8];

                        if (s_axi_wstrb[2])
                            control_reg[23:16] <= s_axi_wdata[23:16];

                        if (s_axi_wstrb[3])
                            control_reg[31:24] <= s_axi_wdata[31:24];

                    end

                    // ------------------------------------------------
                    // DATA REGISTER : 0x08
                    // ------------------------------------------------

                    ADDR_DATA: begin

                        if (s_axi_wstrb[0])
                            data_reg[7:0] <= s_axi_wdata[7:0];

                        if (s_axi_wstrb[1])
                            data_reg[15:8] <= s_axi_wdata[15:8];

                        if (s_axi_wstrb[2])
                            data_reg[23:16] <= s_axi_wdata[23:16];

                        if (s_axi_wstrb[3])
                            data_reg[31:24] <= s_axi_wdata[31:24];

                    end

                    // ------------------------------------------------
                    // Invalid write address
                    // ------------------------------------------------

                    default: begin
                        // No register is modified
                    end

                endcase

                // Write transaction completed
                awaddr_valid <= 1'b0;

                // Generate OKAY response
                s_axi_bvalid <= 1'b1;
                s_axi_bresp  <= 2'b00;

            end

            // ====================================================
            // AXI write response
            // ====================================================

            if (s_axi_bvalid && s_axi_bready) begin

                s_axi_bvalid <= 1'b0;

            end

            // ====================================================
            // AXI read transaction
            // ====================================================

            if (s_axi_arvalid && s_axi_arready) begin

                case (s_axi_araddr)

                    // ------------------------------------------------
                    // CONTROL REGISTER : 0x00
                    // ------------------------------------------------

                    ADDR_CONTROL: begin

                        s_axi_rdata <= control_reg;
                        s_axi_rresp <= 2'b00;

                    end

                    // ------------------------------------------------
                    // STATUS REGISTER : 0x04
                    // ------------------------------------------------

                    ADDR_STATUS: begin

                        s_axi_rdata <= status_reg;
                        s_axi_rresp <= 2'b00;

                    end

                    // ------------------------------------------------
                    // DATA REGISTER : 0x08
                    // ------------------------------------------------

                    ADDR_DATA: begin

                        s_axi_rdata <= data_reg;
                        s_axi_rresp <= 2'b00;

                    end

                    // ------------------------------------------------
                    // Invalid read address
                    // ------------------------------------------------

                    default: begin

                        s_axi_rdata <= '0;

                        // AXI SLVERR response
                        s_axi_rresp <= 2'b10;

                    end

                endcase

                // Read response valid
                s_axi_rvalid <= 1'b1;

            end

            // ====================================================
            // AXI read response
            // ====================================================

            if (s_axi_rvalid && s_axi_rready) begin

                s_axi_rvalid <= 1'b0;

            end

        end

    end

endmodule
