//==============================================================================
// File: simple_ram.sv
// Description: Simple synchronous RAM (4KB)
// Author: Hussin Abdullah
//==============================================================================

module simple_ram #(
    parameter ADDR_WIDTH = 10,
    parameter DATA_WIDTH = 32
)(
    input  logic clk,
    input  logic rst_n,
    mem_if.slave mem_bus
);

    localparam DEPTH = 2**ADDR_WIDTH;
    logic [DATA_WIDTH-1:0] ram [0:DEPTH-1];
    logic [ADDR_WIDTH-1:0] word_addr;
    
    assign word_addr = mem_bus.addr[ADDR_WIDTH+1:2];
    
    //==========================================================================
    // RAM Read/Write Logic
    //==========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_bus.rdata <= '0;
            mem_bus.ready <= 1'b0;
            // Initialize RAM to zero on reset
            for (int i = 0; i < DEPTH; i++) begin
                ram[i] <= '0;
            end
        end else begin
            mem_bus.ready <= 1'b0;
            
            if (mem_bus.valid) begin
                if (mem_bus.we) begin
                    // Write operation with byte enables
                    for (int i = 0; i < 4; i++) begin
                        if (mem_bus.wstrb[i]) begin
                            ram[word_addr][i*8 +: 8] <= mem_bus.wdata[i*8 +: 8];
                        end
                    end
                end else begin
                    // Read operation
                    mem_bus.rdata <= ram[word_addr];
                end
                mem_bus.ready <= 1'b1;
            end
        end
    end

endmodule : simple_ram