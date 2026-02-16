//==============================================================================
// File: riscv_core_wrapper.sv
// Description: Wrapper for PicoRV32 with power control
// Author: Hussin Abdullah
// Date [2026-02-13]
//==============================================================================

import soc_pkg::*;

module riscv_core_wrapper (
    input logic clk,
    input logic rst_n, 

    // Power control
    input logic pwr_en, // Power domain enable
    input logic clk_en, // Clock enable

    // Memory interface (master)
    mem_if.master mem_bus
);

// ==============================================================================
// Clock Gating
// ==============================================================================

logic gated_clk;

// Simple clock gate (for simulation)
// In real design, use ICG (Integrated Clock Gate) cell
assign gated_clk = clk & clk_en;

// ==============================================================================
// Power Domain Logic
// ==============================================================================

logic core_rst_n;
assign core_rst_n = rst_n & pwr_en; // Reset is active if power is off

// ==============================================================================
// PicoRV32 Instantiation
// ==============================================================================

logic picorv_valid;
logic picorv_ready;
logic [31:0] picorv_addr;
logic [31:0] picorv_wdata;
logic [3:0]  picorv_wstrb;
logic [31:0] picorv_rdata;
logic        picorv_instr; // 1 = instruction fetch, 0 = data access

picorv32 #(
    .ENABLE_COUNTERS(1),
    .ENABLE_REGS_DUALPORT(0),
    .LATCHED_MEM_RDATA(1),
    .TWO_STAGE_SHIFT(0),
    .CATCH_MISALIGN(0),
    .CATCH_ILLINSN(0)
)cpu_core(
    .clk (gated_clk),
    .resetn (core_rst_n),

    .mem_valid(picorv_valid),
    .mem_instr (picorv_instr),
    .mem_ready (picorv_ready),
    .mem_addr  (picorv_addr),
    .mem_wdata (picorv_wdata),
    .mem_wstrb (picorv_wstrb),
    .mem_rdata (picorv_rdata),

// Unused signals
    .mem_la_read  (),
    .mem_la_write (),
    .mem_la_addr  (),
    .mem_la_wdata (),
    .mem_la_wstrb (),
        
    .pcpi_valid   (),
    .pcpi_insn    (),
    .pcpi_rs1     (),
    .pcpi_rs2     (),
    .pcpi_wr      (1'b0),
    .pcpi_rd      (32'h0),
    .pcpi_wait    (1'b0),
    .pcpi_ready   (1'b0),
        
    .irq          (32'h0),
    .eoi          (),
        
    .trace_valid  (),
    .trace_data   ()
);

// ==============================================================================
// Interface Adaptation
// ==============================================================================   

assign mem_bus.valid = picorv_valid;
assign mem_bus.addr = picorv_addr;
assign mem_bus.wdata = picorv_wdata;
assign mem_bus.wstrb = picorv_wstrb;
assign mem_bus.we = |picorv_wstrb; // Write if any strobe is set

assign picorv_ready = mem_bus.ready;
assign picorv_rdata = mem_bus.rdata;

endmodule : riscv_core_wrapper