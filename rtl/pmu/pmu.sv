// ==============================================================================
// File: pmu.sv
// Decription: Power Management Unit (PMU) implementation
// Features: 
// - Power domain control
// - Clock gating
// - Power state management
// Author: Hussin Abdullah
// Date [2026-02-13]
// ==============================================================================

import soc_pkg::*;

module pmu (
    input  logic        clk,
    input  logic        rst_n,
    mem_if.slave        mem_bus,
    output logic        core_pwr_en,
    output logic        periph_pwr_en,
    output logic        mem_ret_en,
    output logic        core_clk_en,
    output logic        periph_clk_en,
    output pwr_state_t  current_state,
    output logic [15:0] state_transition_cnt,
    output logic        pwr_good
);

    logic [31:0] ctrl_reg;
    logic [31:0] status_reg;
    logic [31:0] clk_ctrl_reg;
    logic [31:0] pwr_domain_reg;
    logic [7:0]  pwr_seq_timer;
    
    logic sw_pwr_req, sw_clk_req, sw_sleep_req;
    assign sw_pwr_req   = ctrl_reg[0];
    assign sw_clk_req   = ctrl_reg[1];
    assign sw_sleep_req = ctrl_reg[2];
    
    assign status_reg = {
        16'h0,
        8'(current_state),
        pwr_good,
        core_clk_en,
        periph_clk_en,
        core_pwr_en,
        periph_pwr_en,
        mem_ret_en,
        2'b0
    };
    
    //==========================================================================
    // Register Access
    //==========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ctrl_reg       <= 32'h0;
            clk_ctrl_reg   <= 32'h0;
            pwr_domain_reg <= 32'h0;
            mem_bus.rdata  <= 32'h0;
            mem_bus.ready  <= 1'b0;
        end else begin
            mem_bus.ready <= 1'b0;
            
            if (mem_bus.valid) begin
                if (mem_bus.we) begin
                    case (mem_bus.addr[7:0])
                        PMU_REG_CTRL:       ctrl_reg       <= mem_bus.wdata;
                        PMU_REG_CLK_CTRL:   clk_ctrl_reg   <= mem_bus.wdata;
                        PMU_REG_PWR_DOMAIN: pwr_domain_reg <= mem_bus.wdata;
                    endcase
                    mem_bus.ready <= 1'b1;
                end else begin
                    case (mem_bus.addr[7:0])
                        PMU_REG_CTRL:       mem_bus.rdata <= ctrl_reg;
                        PMU_REG_STATUS:     mem_bus.rdata <= status_reg;
                        PMU_REG_CLK_CTRL:   mem_bus.rdata <= clk_ctrl_reg;
                        PMU_REG_PWR_DOMAIN: mem_bus.rdata <= pwr_domain_reg;
                        default:            mem_bus.rdata <= 32'hDEAD_BEEF;
                    endcase
                    mem_bus.ready <= 1'b1;
                end
            end
        end
    end
    
    //==========================================================================
    // State Machine (Simplified - Combined)
    //==========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= PWR_STATE_OFF;
            state_transition_cnt <= 16'h0;
            pwr_seq_timer <= 8'h0;
        end else begin
            case (current_state)
                PWR_STATE_OFF: begin
                   current_state <= PWR_STATE_RESET; // CORRECT
                 //PWR_STATE_OFF: begin
                    //current_state <= PWR_STATE_ACTIVE;  // WRONG - Skips reset state     
                    state_transition_cnt <= state_transition_cnt + 1'b1;
                    pwr_seq_timer <= 8'h0;
                end
                
                PWR_STATE_RESET: begin
                    if (pwr_seq_timer >= 8'd10) begin
                        current_state <= PWR_STATE_INIT;
                        state_transition_cnt <= state_transition_cnt + 1'b1;
                        pwr_seq_timer <= 8'h0;
                    end else begin
                        pwr_seq_timer <= pwr_seq_timer + 1'b1;
                    end
                end
                
                PWR_STATE_INIT: begin
                    if (pwr_seq_timer >= 8'd20) begin
                        current_state <= PWR_STATE_ACTIVE;
                        state_transition_cnt <= state_transition_cnt + 1'b1;
                        pwr_seq_timer <= 8'h0;
                    end else begin
                        pwr_seq_timer <= pwr_seq_timer + 1'b1;
                    end
                end
                
                PWR_STATE_ACTIVE: begin
                    pwr_seq_timer <= pwr_seq_timer + 1'b1;
                    if (sw_sleep_req) begin
                        current_state <= PWR_STATE_SLEEP;
                        state_transition_cnt <= state_transition_cnt + 1'b1;
                    end
                end
                
                PWR_STATE_SLEEP: begin
                    if (!sw_sleep_req) begin
                        current_state <= PWR_STATE_ACTIVE;
                        state_transition_cnt <= state_transition_cnt + 1'b1;
                    end
                end
                
                default: begin
                    current_state <= PWR_STATE_RESET;
                end
            endcase
        end
    end
    
    //==========================================================================
    // Power Control Outputs
    //==========================================================================
    
    always_comb begin
        core_pwr_en    = 1'b1;  // Always on for simplicity
        periph_pwr_en  = 1'b0;
        mem_ret_en     = 1'b0;
        core_clk_en    = 1'b1;  // Always on for simplicity
        periph_clk_en  = 1'b0;
        pwr_good       = 1'b0;
        
        case (current_state)
            PWR_STATE_OFF: begin
                core_clk_en   = 1'b1;  // Enable immediately
            end
            
            PWR_STATE_RESET: begin
                core_clk_en   = 1'b1;
                mem_ret_en    = 1'b1;
            end
            
            PWR_STATE_INIT: begin
                periph_pwr_en = 1'b1;
                core_clk_en   = 1'b1;
            end
            
            PWR_STATE_ACTIVE: begin
                periph_pwr_en = 1'b1;
                core_clk_en   = 1'b1;
                periph_clk_en = 1'b1;
                pwr_good      = 1'b1;
            end
            
            PWR_STATE_SLEEP: begin
                mem_ret_en    = 1'b1;
            end
        endcase
    end

endmodule : pmu

