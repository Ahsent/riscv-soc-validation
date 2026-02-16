//==============================================================================
// File: mem_interconnect.sv
// Description: Simple address decoder and interconnect
// Routes CPU requests to: Boot ROM, RAM, or PMU based on address
// Author: Hussin Abdullah
// Date [2026-02-14]
//==============================================================================

import soc_pkg::*;

module mem_interconnect (
    input logic clk,
    input logic rst_n,
    mem_if.slave  cpu_bus,
    mem_if.master boot_rom_bus,
    mem_if.master ram_bus,
    mem_if.master pmu_bus
);

    typedef enum logic [1:0] {
        SEL_NONE     = 2'b00,
        SEL_BOOT_ROM = 2'b01,
        SEL_RAM      = 2'b10,
        SEL_PMU      = 2'b11
    } device_sel_t;
    
    device_sel_t device_sel;
    device_sel_t device_sel_reg;
    
    //==========================================================================
    // Address Decoding
    //==========================================================================
    
    always_comb begin
        device_sel = SEL_NONE;
        
        if (cpu_bus.addr >= BOOT_ROM_BASE && 
            cpu_bus.addr < (BOOT_ROM_BASE + BOOT_ROM_SIZE)) begin
            device_sel = SEL_BOOT_ROM;
        end
        else if (cpu_bus.addr >= RAM_BASE && 
                 cpu_bus.addr < (RAM_BASE + RAM_SIZE)) begin
            device_sel = SEL_RAM;
        end
        else if (cpu_bus.addr >= PMU_BASE && 
                 cpu_bus.addr < (PMU_BASE + PMU_SIZE)) begin
            device_sel = SEL_PMU;
        end
    end
    
    //==========================================================================
    // Request Routing - Boot ROM
    //==========================================================================
    
    always_comb begin
        boot_rom_bus.addr  = cpu_bus.addr;
        boot_rom_bus.wdata = cpu_bus.wdata;
        boot_rom_bus.wstrb = cpu_bus.wstrb;
        boot_rom_bus.we    = cpu_bus.we;
        boot_rom_bus.valid = cpu_bus.valid && (device_sel == SEL_BOOT_ROM);
    end
    
    //==========================================================================
    // Request Routing - RAM
    //==========================================================================
    
    always_comb begin
        ram_bus.addr  = cpu_bus.addr;
        ram_bus.wdata = cpu_bus.wdata;
        ram_bus.wstrb = cpu_bus.wstrb;
        ram_bus.we    = cpu_bus.we;
        ram_bus.valid = cpu_bus.valid && (device_sel == SEL_RAM);
    end
    
    //==========================================================================
    // Request Routing - PMU
    //==========================================================================
    
    always_comb begin
        pmu_bus.addr  = cpu_bus.addr;
        pmu_bus.wdata = cpu_bus.wdata;
        pmu_bus.wstrb = cpu_bus.wstrb;
        pmu_bus.we    = cpu_bus.we;
        pmu_bus.valid = cpu_bus.valid && (device_sel == SEL_PMU);
    end
    
    //==========================================================================
    // Response Routing
    //==========================================================================
    
    // Register device selection for read data mux
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            device_sel_reg <= SEL_NONE;
        end else if (cpu_bus.valid) begin
            device_sel_reg <= device_sel;
        end
    end
    
    // Multiplex read data
    always_comb begin
        case (device_sel_reg)
            SEL_BOOT_ROM: cpu_bus.rdata = boot_rom_bus.rdata;
            SEL_RAM:      cpu_bus.rdata = ram_bus.rdata;
            SEL_PMU:      cpu_bus.rdata = pmu_bus.rdata;
            default:      cpu_bus.rdata = 32'hDEADBEEF;
        endcase
    end
    
    // OR together ready signals
    assign cpu_bus.ready = boot_rom_bus.ready | ram_bus.ready | pmu_bus.ready;

endmodule : mem_interconnect
