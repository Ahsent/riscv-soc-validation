// ==============================================================================
// File: soc_pkg.sv
// Decription: Common definitions for SoC design
// Author: Hussin Abdullah
// Date [2026-02-13]
// ==============================================================================

package soc_pkg;
  // =============================================================================
  // Memory Map
  // =============================================================================
  localparam logic [31:0] BOOT_ROM_BASE = 32'h0000_0000;
  localparam logic [31:0] BOOT_ROM_SIZE = 32'h0000_1000; // 4 KB

  localparam logic [31:0] RAM_BASE      = 32'h0000_1000;
  localparam logic [31:0] RAM_SIZE      = 32'h0000_1000; // 4 KB

  localparam logic [31:0] PMU_BASE      = 32'h8000_0000;
  localparam logic [31:0] PMU_SIZE      = 32'h0000_0100; // 256B

  localparam logic [31:0] PERIPH_BASE   = 32'h8000_1000;

  // ==============================================================================
  // Boot Sequence Stages
  // ==============================================================================

  typedef enum logic [3:0] {
    BOOT_STAGE_POR         = 4'h0, // Power-On Reset
    BOOT_STAGE_CLK_INIT    = 4'h1, // Clock Initialization
    BOOT_STAGE_MEM_INIT    = 4'h2, // Memory Initialization
    BOOT_STAGE_PMU_INIT    = 4'h3, // PMU Initialization
    BOOT_STAGE_PERIPH_INIT = 4'h4, // Peripheral Initialization
    BOOT_STAGE_COMPLETE    = 4'hF // Boot Complete
  } boot_stage_t;

  // ==============================================================================
  // Power Management States
  // =============================================================================

  typedef enum logic [2:0] {
    PWR_STATE_OFF        = 3'b000, // Power Off
    PWR_STATE_RESET      = 3'b001, // Reset State
    PWR_STATE_INIT       = 3'b010, // Initialization State
    PWR_STATE_ACTIVE     = 3'b011, // Active State
    PWR_STATE_SLEEP      = 3'b100, // Sleep State
    PWR_STATE_DEEP_SLEEP = 3'b101 // Deep Sleep State
  } pwr_state_t;


  // ==============================================================================
  // Register Map for PMU
  // ==============================================================================

  localparam logic [7:0] PMU_REG_CTRL       = 8'h00; // Control register
  localparam logic [7:0] PMU_REG_STATUS     = 8'h04; // Status register
  localparam logic [7:0] PMU_REG_CLK_CTRL   = 8'h08; // Clock control register
  localparam logic [7:0] PMU_REG_PWR_DOMAIN = 8'h0C; // Power domain register


// =============================================================================
// Boot Marker Addresses (for validation)
// =============================================================================

localparam logic [31:0] BOOT_MARKER_ADDR = 32'h8000_00F0; // Address to store boot marker
localparam logic [31:0] BOOT_MARKER_STAGE2 = 32'hB002_0002;
localparam logic [31:0] BOOT_MARKER_STAGE3 = 32'hB003_0003;
localparam logic [31:0] BOOT_MARKER_STAGE4 = 32'hB004_0004;
localparam logic [31:0] BOOT_MARKER_COMPLETE = 32'hB001_FFFF;

endpackage : soc_pkg