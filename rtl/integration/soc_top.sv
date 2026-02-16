//==============================================================================
// File: soc_top.sv
// Description: Top-level SoC integration
// Author: Hussin Abdullah
//==============================================================================

import soc_pkg::*;

module soc_top (
    input  logic        clk,
    input  logic        rst_n,
    output boot_stage_t boot_stage,
    output logic        boot_complete,
    output pwr_state_t  pmu_state,
    output logic        pwr_good
);

    //==========================================================================
    // Internal Signals
    //==========================================================================
    
    logic core_pwr_en;
    logic periph_pwr_en;
    logic mem_ret_en;
    logic core_clk_en;
    logic periph_clk_en;
    logic [15:0] state_transition_cnt;
    logic [31:0] boot_cycle_cnt;
    
    //==========================================================================
    // Memory Interfaces
    //==========================================================================
    
    mem_if cpu_bus      (.clk(clk), .rst_n(rst_n));
    mem_if boot_rom_bus (.clk(clk), .rst_n(rst_n));
    mem_if ram_bus      (.clk(clk), .rst_n(rst_n));
    mem_if pmu_bus      (.clk(clk), .rst_n(rst_n));
    
    //==========================================================================
    // Module Instantiations
    //==========================================================================
    
    // RISC-V Core with Power Control
    riscv_core_wrapper u_cpu (
        .clk     (clk),
        .rst_n   (rst_n),
        .pwr_en  (core_pwr_en),
        .clk_en  (core_clk_en),
        .mem_bus (cpu_bus.master)
    );
    
    // Memory Interconnect
    mem_interconnect u_interconnect (
        .clk          (clk),
        .rst_n        (rst_n),
        .cpu_bus      (cpu_bus.slave),
        .boot_rom_bus (boot_rom_bus.master),
        .ram_bus      (ram_bus.master),
        .pmu_bus      (pmu_bus.master)
    );
    
    // Boot ROM
    boot_rom u_boot_rom (
        .clk            (clk),
        .rst_n          (rst_n),
        .mem_bus        (boot_rom_bus.slave),
        .boot_stage     (boot_stage),
        .boot_complete  (boot_complete),
        .boot_cycle_cnt (boot_cycle_cnt)
    );
    
    // RAM
    simple_ram #(
        .ADDR_WIDTH (10),
        .DATA_WIDTH (32)
    ) u_ram (
        .clk     (clk),
        .rst_n   (rst_n),
        .mem_bus (ram_bus.slave)
    );
    
    // Power Management Unit
    pmu u_pmu (
        .clk                  (clk),
        .rst_n                (rst_n),
        .mem_bus              (pmu_bus.slave),
        .core_pwr_en          (core_pwr_en),
        .periph_pwr_en        (periph_pwr_en),
        .mem_ret_en           (mem_ret_en),
        .core_clk_en          (core_clk_en),
        .periph_clk_en        (periph_clk_en),
        .current_state        (pmu_state),
        .state_transition_cnt (state_transition_cnt),
        .pwr_good             (pwr_good)
    );

endmodule : soc_top