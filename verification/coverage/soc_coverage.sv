//============================================================================
// File: soc_coverage.sv
// Description: Functional coverage for SoC validation
// Author: Hussin Abdullah
// Date: 2026-02-18
//============================================================================

module soc_coverage
    import soc_pkg::*;
(
    input logic clk,
    input logic rst_n,
    input pwr_state_t pmu_state,
    input boot_stage_t boot_stage,
    input logic boot_complete,
    input logic pwr_good,
    input logic [31:0] mem_addr,
    input logic mem_valid
);

    //===============================================================
    // COVERGROUP 1: Boot Stage Coverage
    //===============================================================

    covergroup cg_boot_stages @(posedge clk);
        option.per_instance = 1;
        option.name = "boot_stages";
        option.comment = "Coverage of all boot stages";

        // Cover each individual stage
        cp_stage: coverpoint boot_stage {
            bins por = {BOOT_STAGE_POR};
            bins clk_init     = {BOOT_STAGE_CLK_INIT};
            bins mem_init     = {BOOT_STAGE_MEM_INIT};
            bins pmu_init     = {BOOT_STAGE_PMU_INIT};
            bins periph_init  = {BOOT_STAGE_PERIPH_INIT};
            bins complete     = {BOOT_STAGE_COMPLETE};
        }
        
               // Cover stage-to-stage transitions
        cp_transitions: coverpoint boot_stage {
            bins seq_por_to_clk     = (BOOT_STAGE_POR => BOOT_STAGE_CLK_INIT);
            bins seq_clk_to_mem     = (BOOT_STAGE_CLK_INIT => BOOT_STAGE_MEM_INIT);
            bins seq_mem_to_pmu     = (BOOT_STAGE_MEM_INIT => BOOT_STAGE_PMU_INIT);
            bins seq_pmu_to_periph  = (BOOT_STAGE_PMU_INIT => BOOT_STAGE_PERIPH_INIT);
            bins seq_periph_to_done = (BOOT_STAGE_PERIPH_INIT => BOOT_STAGE_COMPLETE);
        }
    endgroup
    
    //==========================================================================
    // COVERGROUP 2: PMU State Coverage
    //==========================================================================
    
    covergroup cg_pmu_states @(posedge clk);
        option.per_instance = 1;
        option.name = "pmu_states";
        option.comment = "Coverage of PMU power states";
        
        // Cover each PMU state
        cp_state: coverpoint pmu_state {
            bins off        = {PWR_STATE_OFF};
            bins reset      = {PWR_STATE_RESET};
            bins init       = {PWR_STATE_INIT};
            bins active     = {PWR_STATE_ACTIVE};
            bins sleep      = {PWR_STATE_SLEEP};
            bins deep_sleep = {PWR_STATE_DEEP_SLEEP};
        }
        
        // Cover state transitions
        cp_transitions: coverpoint pmu_state {
            bins off_to_reset   = (PWR_STATE_OFF => PWR_STATE_RESET);
            bins reset_to_init  = (PWR_STATE_RESET => PWR_STATE_INIT);
            bins init_to_active = (PWR_STATE_INIT => PWR_STATE_ACTIVE);
            bins active_to_sleep = (PWR_STATE_ACTIVE => PWR_STATE_SLEEP);
            bins sleep_to_active = (PWR_STATE_SLEEP => PWR_STATE_ACTIVE);
        }
    endgroup
    
    //==========================================================================
    // COVERGROUP 3: Memory Region Access Coverage
    //==========================================================================
    
    covergroup cg_memory_regions @(posedge clk iff (mem_valid));
        option.per_instance = 1;
        option.name = "memory_regions";
        option.comment = "Coverage of memory-mapped regions accessed";
        
        cp_region: coverpoint mem_addr {
            bins boot_rom = {[BOOT_ROM_BASE : BOOT_ROM_BASE + BOOT_ROM_SIZE - 1]};
            bins ram      = {[RAM_BASE : RAM_BASE + RAM_SIZE - 1]};
            bins pmu_regs = {[PMU_BASE : PMU_BASE + PMU_SIZE - 1]};
            illegal_bins unmapped = default;
        }
        
        // Cover specific boot ROM regions
        cp_boot_rom_sections: coverpoint mem_addr {
            bins stage0 = {[32'h0000_0000 : 32'h0000_000C]};  // POR
            bins stage1 = {[32'h0000_0010 : 32'h0000_002C]};  // CLK_INIT
            bins stage2 = {[32'h0000_0030 : 32'h0000_004C]};  // MEM_INIT
            bins stage3 = {[32'h0000_0050 : 32'h0000_007C]};  // PMU_INIT
            bins stage4 = {[32'h0000_0080 : 32'h0000_00BC]};  // PERIPH_INIT
            bins stage5 = {[32'h0000_00C0 : 32'h0000_00FF]};  // COMPLETE
        }
    endgroup
    
    //==========================================================================
    // COVERGROUP 4: Boot Completion Scenarios
    //==========================================================================
    
    covergroup cg_boot_completion @(posedge clk);
        option.per_instance = 1;
        option.name = "boot_completion";
        option.comment = "Cross-coverage of boot complete with power state";
        
        cp_boot_done: coverpoint boot_complete {
            bins not_done = {0};
            bins done     = {1};
        }
        
        cp_pwr_good: coverpoint pwr_good {
            bins not_good = {0};
            bins good     = {1};
        }
        
        // Cross coverage: boot complete should happen with power good
        cross_boot_pwr: cross cp_boot_done, cp_pwr_good {
            bins boot_with_power = binsof(cp_boot_done.done) && 
                                   binsof(cp_pwr_good.good);
            bins boot_without_power = binsof(cp_boot_done.done) && 
                                      binsof(cp_pwr_good.not_good);
        }
    endgroup
    
    //==========================================================================
    // Coverage Instances
    //==========================================================================
    
    cg_boot_stages boot_cov;
    cg_pmu_states pmu_cov;
    cg_memory_regions mem_cov;
    cg_boot_completion completion_cov;
    
    initial begin
        boot_cov = new();
        pmu_cov = new();
        mem_cov = new();
        completion_cov = new();
    end
    
    //==========================================================================
    // Coverage Reporting (runs at end of simulation)
    //==========================================================================
    
    final begin
        real boot_coverage, pmu_coverage, mem_coverage, completion_coverage;
        real total_coverage;
        
        // Get coverage percentages
        boot_coverage = boot_cov.get_inst_coverage();
        pmu_coverage = pmu_cov.get_inst_coverage();
        mem_coverage = mem_cov.get_inst_coverage();
        completion_coverage = completion_cov.get_inst_coverage();
        
        // Calculate average
        total_coverage = (boot_coverage + pmu_coverage + mem_coverage + completion_coverage) / 4.0;
        
        $display("");
        $display("========================================");
        $display("  Functional Coverage Report");
        $display("========================================");
        $display("Boot Stages:    %6.2f%%", boot_coverage);
        $display("PMU States:     %6.2f%%", pmu_coverage);
        $display("Memory Regions: %6.2f%%", mem_coverage);
        $display("Boot Complete:  %6.2f%%", completion_coverage);
        $display("----------------------------------------");
        $display("Total Coverage: %6.2f%%", total_coverage);
        $display("========================================");
        
        // Coverage assessment
        if (total_coverage >= 90.0) begin
            $display("✓ EXCELLENT - Coverage goal achieved!");
        end else if (total_coverage >= 75.0) begin
            $display("✓ GOOD - Coverage acceptable");
        end else if (total_coverage >= 50.0) begin
            $display("⚠ WARNING - Coverage below target");
        end else begin
            $display("✗ POOR - Significant coverage gaps");
        end
        $display("========================================");
        $display("");
    end

endmodule : soc_coverage