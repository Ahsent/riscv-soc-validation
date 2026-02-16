//==============================================================================
// File : boot_rom.sv
// Description: Boot ROM with staged initialization sequence
// Size 1KB (256 x 32-bit words)
// Author: Hussin Abdullah
// Date [2026-02-13]
//==============================================================================

import soc_pkg::*;

module boot_rom (
    input  logic        clk,
    input  logic        rst_n,
    mem_if.slave        mem_bus,
    output boot_stage_t boot_stage,
    output logic        boot_complete,
    output logic [31:0] boot_cycle_cnt
);

    //==========================================================================
    // ROM Storage
    //==========================================================================
    
    localparam ROM_DEPTH = 256;  // 1KB / 4 bytes per word
    logic [31:0] rom_data [0:ROM_DEPTH-1];
    
    //==========================================================================
    // Boot Stage Tracking
    //==========================================================================
    
    boot_stage_t current_stage;
    logic [31:0] last_addr;
    logic [31:0] cycle_counter;
    
    assign boot_stage = current_stage;
    assign boot_cycle_cnt = cycle_counter;
    
    //==========================================================================
    // Stage Detection Based on PC Address
    //==========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cycle_counter  <= 32'h0;
            current_stage  <= BOOT_STAGE_POR;
            boot_complete  <= 1'b0;
            last_addr      <= 32'h0;
        end else begin
            cycle_counter <= cycle_counter + 1'b1;
            
            if (mem_bus.valid && !mem_bus.we) begin
                last_addr <= mem_bus.addr;
                
                // Detect boot stages based on PC address ranges
                if (mem_bus.addr < 32'h10) begin
                    if (current_stage != BOOT_STAGE_POR) begin
                        current_stage <= BOOT_STAGE_POR;
                    end
                end
                else if (mem_bus.addr >= 32'h10 && mem_bus.addr < 32'h30) begin
                    if (current_stage != BOOT_STAGE_CLK_INIT) begin
                        current_stage <= BOOT_STAGE_CLK_INIT;
                    end
                end
                else if (mem_bus.addr >= 32'h30 && mem_bus.addr < 32'h50) begin
                    if (current_stage != BOOT_STAGE_MEM_INIT) begin
                        current_stage <= BOOT_STAGE_MEM_INIT;
                    end
                end
                else if (mem_bus.addr >= 32'h50 && mem_bus.addr < 32'h80) begin
                    if (current_stage != BOOT_STAGE_PMU_INIT) begin
                        current_stage <= BOOT_STAGE_PMU_INIT;
                    end
                end
                else if (mem_bus.addr >= 32'h80 && mem_bus.addr < 32'hC0) begin
                    if (current_stage != BOOT_STAGE_PERIPH_INIT) begin
                        current_stage <= BOOT_STAGE_PERIPH_INIT;
                    end
                end
                else if (mem_bus.addr >= 32'hC0) begin
                    if (current_stage != BOOT_STAGE_COMPLETE) begin
                        current_stage <= BOOT_STAGE_COMPLETE;
                        boot_complete <= 1'b1;
                    end
                end
            end
        end
    end
    
    //==========================================================================
    // ROM Read Logic
    //==========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_bus.rdata <= 32'h0;
            mem_bus.ready <= 1'b0;
        end else begin
            mem_bus.ready <= 1'b0;
            
            if (mem_bus.valid && !mem_bus.we) begin
                logic [9:0] word_addr;
                word_addr = mem_bus.addr[11:2];
                
                if (word_addr < ROM_DEPTH) begin
                    mem_bus.rdata <= rom_data[word_addr];
                end else begin
                    mem_bus.rdata <= 32'h0000_0013;  // NOP for out of range
                end
                
                mem_bus.ready <= 1'b1;
            end
        end
    end
    
    //==========================================================================
    // ROM Content Initialization
    //==========================================================================
    
    initial begin
        // Initialize all ROM to NOP (ADDI x0, x0, 0)
        for (int i = 0; i < ROM_DEPTH; i++) begin
            rom_data[i] = 32'h0000_0013;
        end
        
        //----------------------------------------------------------------------
        // Simplified Boot Sequence - Just NOPs and Jumps
        // No real hardware initialization, just demonstrates stage progression
        //----------------------------------------------------------------------
        
        // STAGE 0: Power-On Reset (Address 0x00-0x0C, Word 0-3)
        rom_data[0]  = 32'h0000_0013;  // NOP
        rom_data[1]  = 32'h0000_0013;  // NOP
        rom_data[2]  = 32'h0000_0013;  // NOP
        rom_data[3]  = 32'h0100_006F;  // JAL x0, 16 (jump to addr 0x10)
        
        // STAGE 1: Clock Initialization (Address 0x10-0x2C, Word 4-11)
        rom_data[4]  = 32'h0000_0013;  // NOP
        rom_data[5]  = 32'h0000_0013;  // NOP
        rom_data[6]  = 32'h0000_0013;  // NOP
        rom_data[7]  = 32'h0000_0013;  // NOP
        rom_data[8]  = 32'h0000_0013;  // NOP
        rom_data[9]  = 32'h0000_0013;  // NOP
        rom_data[10] = 32'h0000_0013;  // NOP
        rom_data[11] = 32'h0200_006F;  // JAL x0, 32 (jump to addr 0x30)
        
        // STAGE 2: Memory Initialization (Address 0x30-0x4C, Word 12-19)
        rom_data[12] = 32'h0000_0013;  // NOP
        rom_data[13] = 32'h0000_0013;  // NOP
        rom_data[14] = 32'h0000_0013;  // NOP
        rom_data[15] = 32'h0000_0013;  // NOP
        rom_data[16] = 32'h0000_0013;  // NOP
        rom_data[17] = 32'h0000_0013;  // NOP
        rom_data[18] = 32'h0000_0013;  // NOP
        rom_data[19] = 32'h0200_006F;  // JAL x0, 32 (jump to addr 0x50)
        
        // STAGE 3: PMU Initialization (Address 0x50-0x7C, Word 20-31)
        rom_data[20] = 32'h0000_0013;  // NOP
        rom_data[21] = 32'h0000_0013;  // NOP
        rom_data[22] = 32'h0000_0013;  // NOP
        rom_data[23] = 32'h0000_0013;  // NOP
        rom_data[24] = 32'h0000_0013;  // NOP
        rom_data[25] = 32'h0000_0013;  // NOP
        rom_data[26] = 32'h0000_0013;  // NOP
        rom_data[27] = 32'h0000_0013;  // NOP
        rom_data[28] = 32'h0000_0013;  // NOP
        rom_data[29] = 32'h0000_0013;  // NOP
        rom_data[30] = 32'h0000_0013;  // NOP
        rom_data[31] = 32'h0300_006F;  // JAL x0, 48 (jump to addr 0x80)
        
        // STAGE 4: Peripheral Initialization (Address 0x80-0xBC, Word 32-47)
        rom_data[32] = 32'h0000_0013;  // NOP
        rom_data[33] = 32'h0000_0013;  // NOP
        rom_data[34] = 32'h0000_0013;  // NOP
        rom_data[35] = 32'h0000_0013;  // NOP
        rom_data[36] = 32'h0000_0013;  // NOP
        rom_data[37] = 32'h0000_0013;  // NOP
        rom_data[38] = 32'h0000_0013;  // NOP
        rom_data[39] = 32'h0000_0013;  // NOP
        rom_data[40] = 32'h0000_0013;  // NOP
        rom_data[41] = 32'h0000_0013;  // NOP
        rom_data[42] = 32'h0000_0013;  // NOP
        rom_data[43] = 32'h0000_0013;  // NOP
        rom_data[44] = 32'h0000_0013;  // NOP
        rom_data[45] = 32'h0000_0013;  // NOP
        rom_data[46] = 32'h0000_0013;  // NOP
        rom_data[47] = 32'h0400_006F;  // JAL x0, 64 (jump to addr 0xC0)
        
        // STAGE 5: Boot Complete - Infinite Loop (Address 0xC0+, Word 48+)
        rom_data[48] = 32'h0000_0013;  // NOP
        rom_data[49] = 32'h0000_0013;  // NOP
        rom_data[50] = 32'h0000_0013;  // NOP
        rom_data[51] = 32'h0000_006F;  // JAL x0, 0 (infinite loop - stay at 0xCC)
    end

endmodule : boot_rom