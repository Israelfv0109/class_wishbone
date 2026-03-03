`timescale 1ns / 1ps

module wb_top #(
    // ---- PARAMETER MASTERS, INTERCONNECT & SLAVES ---
    parameter AW = 16,
    parameter DW = 32,
    //-------- PARAMETERS INTERCONNECT -----
    parameter MEM_BASE = 16'h0000,
    parameter MEM_SIZE = 16'h1000,    // 4 KB
    parameter REG_BASE = 16'h1000,
    parameter REG_SIZE = 16'h0004,    // 1 word
    parameter WB2_BASE = 16'h2000,
    parameter WB2_SIZE = 16'h0100,     // 256 bytes (64 x 32-bit words)  
    // ------ PARAMETER SLAVES-----
    parameter DEPTH = 1024,
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 16,
    parameter SELECT_WIDTH = (DATA_WIDTH/8)
    
)(
    input logic clk,
    input logic rst_n,
    
    //-------- MASTERS --------
    //-------- MASTER 0 ---------
    // ---- Command interface ----
    input  logic [AW-1:0]   m0_cmd_addr,
    input  logic [DW-1:0]   m0_cmd_wdata,
    input  logic            m0_cmd_we,
    input  logic            m0_cmd_valid,
    output logic            m0_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m0_rsp_rdata,
    output logic            m0_rsp_valid,
    
    //-------- MASTER 1 ---------
    
    // ---- Command interface ----
    input  logic [AW-1:0]   m1_cmd_addr,
    input  logic [DW-1:0]   m1_cmd_wdata,
    input  logic            m1_cmd_we,
    input  logic            m1_cmd_valid,
    output logic            m1_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m1_rsp_rdata,
    output logic            m1_rsp_valid,
    
    //-------- SLAVES ---------
    
    output logic [DW - 1:0] reg_out
);

    //---- SIGNALS INTERCONNECT  ------
    
    // ---- Master 0 (higher priority) ----
    logic [AW-1:0] m0_adr_i;
    logic [DW-1:0] m0_dat_i;
    logic [DW-1:0] m0_dat_o;
    logic           m0_we_i;
    logic [3:0]     m0_sel_i;
    logic           m0_stb_i;
    logic           m0_cyc_i;
    logic           m0_ack_o;
    logic           m0_err_o;

    // ---- Master 1 (lower priority) ----
    logic [AW-1:0] m1_adr_i;
    logic [DW-1:0] m1_dat_i;
    logic [DW-1:0] m1_dat_o;
    logic           m1_we_i;
    logic [3:0]     m1_sel_i;
    logic           m1_stb_i;
    logic           m1_cyc_i;
    logic           m1_ack_o;
    logic           m1_err_o;

    // ---- Slave 0 (wb_mem) ----
    logic [AW-1:0] s0_adr_o;
    logic [DW-1:0] s0_dat_o;   // write data  IC -> slave
    logic [DW-1:0] s0_dat_i;   // read  data  slave -> IC
    logic           s0_we_o;
    logic [3:0]     s0_sel_o;
    logic           s0_stb_o;
    logic           s0_cyc_o;
    logic           s0_ack_i;
    logic           s0_err_i;

    // ---- Slave 1 (wb_reg) ----
    
    logic [AW-1:0] s1_adr_o;
    logic [DW-1:0] s1_dat_o;   // write data  IC -> slave
    logic [DW-1:0] s1_dat_i;   // read  data  slave -> IC
    logic           s1_we_o;
    logic [3:0]     s1_sel_o;
    logic           s1_stb_o;
    logic           s1_cyc_o;
    logic           s1_ack_i;
    logic           s1_err_i;
    
   // ---- Slave 2 (wb_ram) - no err port, wb_ram does not provide one ----
   
    logic [AW-1:0] s2_adr_o;
    logic [DW-1:0] s2_dat_o;   // write data  IC -> slave
    logic [DW-1:0] s2_dat_i;   // read  data  slave -> IC
    logic           s2_we_o;
    logic [3:0]     s2_sel_o;
    logic           s2_stb_o;
    logic           s2_cyc_o;
    logic           s2_ack_i;
    
    wb_master_top #(
        .AW(AW),
        .DW(DW)
    ) wb_master_final (
        .clk(clk),
        .rst_n(rst_n),
        //----- MASTER 0 --------
        .m0_cmd_addr(m0_cmd_addr),
        .m0_cmd_wdata(m0_cmd_wdata),
        .m0_cmd_we(m0_cmd_we),
        .m0_cmd_valid(m0_cmd_valid),
        .m0_cmd_ready(m0_cmd_ready),
        
        .m0_rsp_rdata(m0_rsp_rdata),
        .m0_rsp_valid(m0_rsp_valid), 
           
        .m0_wbm_adr_o(m0_adr_i),
        .m0_wbm_dat_o(m0_dat_i),
        .m0_wbm_dat_i(m0_dat_o),
        .m0_wbm_we_o(m0_we_i),
        .m0_wbm_sel_o(m0_sel_i),
        .m0_wbm_stb_o(m0_stb_i),
        .m0_wbm_cyc_o(m0_cyc_i),
        .m0_wbm_ack_i(m0_ack_o),
        .m0_wbm_err_i(m0_err_o),
        
        //----- MASTER 1 --------
        
        .m1_cmd_addr(m1_cmd_addr),
        .m1_cmd_wdata(m1_cmd_wdata),
        .m1_cmd_we(m1_cmd_we),
        .m1_cmd_valid(m1_cmd_valid),
        .m1_cmd_ready(m1_cmd_ready),
        
        .m1_rsp_rdata(m1_rsp_rdata),
        .m1_rsp_valid(m1_rsp_valid),
        
        .m1_wbm_adr_o(m1_adr_i),
        .m1_wbm_dat_o(m1_dat_i),
        .m1_wbm_dat_i(m1_dat_o),
        .m1_wbm_we_o(m1_we_i),
        .m1_wbm_sel_o(m1_sel_i),
        .m1_wbm_stb_o(m1_stb_i),
        .m1_wbm_cyc_o(m1_cyc_i),
        .m1_wbm_ack_i(m1_ack_o),
        .m1_wbm_err_i(m1_err_o)
    );
    
    //------ INSTANTIATION INTERCONNECT -------
    
    wb_interconnect #(
        .AW(AW),
        .DW(DW),
        .MEM_BASE(MEM_BASE),
        .MEM_SIZE(MEM_SIZE),    
        .REG_BASE(REG_BASE),
        .REG_SIZE(REG_SIZE),    
        .WB2_BASE(WB2_BASE),
        .WB2_SIZE(WB2_SIZE)   
    ) wb_interconnect_final (
        .clk(clk),
        .rst_n(rst_n),

    //-------- MASTER 0 ----------
        .m0_adr_i(m0_adr_i),
        .m0_dat_i(m0_dat_i),
        .m0_dat_o(m0_dat_o),
        .m0_we_i(m0_we_i),
        .m0_sel_i(m0_sel_i),
        .m0_stb_i(m0_stb_i),
        .m0_cyc_i(m0_cyc_i),
        .m0_ack_o(m0_ack_o),
        .m0_err_o(m0_err_o),
    
    //--------- MASTER 1 ----------

        .m1_adr_i(m1_adr_i),
        .m1_dat_i(m1_dat_i),
        .m1_dat_o(m1_dat_o),
        .m1_we_i(m1_we_i),
        .m1_sel_i(m1_sel_i),
        .m1_stb_i(m1_stb_i),
        .m1_cyc_i(m1_cyc_i),
        .m1_ack_o(m1_ack_o),
        .m1_err_o(m1_err_o),
    
    //--------- MEM ---------------
        .s0_adr_o(s0_adr_o),
        .s0_dat_o(s0_dat_o),   
        .s0_dat_i(s0_dat_i),  
        .s0_we_o(s0_we_o),
        .s0_sel_o(s0_sel_o),
        .s0_stb_o(s0_stb_o),
        .s0_cyc_o(s0_cyc_o),
        .s0_ack_i(s0_ack_i),
        .s0_err_i(s0_err_i),
    
    //---------- REG -------------

        .s1_adr_o(s1_adr_o),
        .s1_dat_o(s1_dat_o), 
        .s1_dat_i(s1_dat_i), 
        .s1_we_o(s1_we_o),
        .s1_sel_o(s1_sel_o),
        .s1_stb_o(s1_stb_o),
        .s1_cyc_o(s1_cyc_o),
        .s1_ack_i(s1_ack_i),
        .s1_err_i(s1_err_i),
        

    //---------- RAM --------------

        .s2_adr_o(s2_adr_o),
        .s2_dat_o(s2_dat_o), 
        .s2_dat_i(s2_dat_i),
        .s2_we_o(s2_we_o),
        .s2_sel_o(s2_sel_o),
        .s2_stb_o(s2_stb_o),
        .s2_cyc_o(s2_cyc_o),
        .s2_ack_i(s2_ack_i)
    );
    
    
    
    //------INSTANTIATION SLAVES ---------
    
    wb_slaves_top #(
        .AW(AW),
        .DW(DW),
        .DEPTH(DEPTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .SELECT_WIDTH(SELECT_WIDTH)
    
    ) wb_slaves_final (
       .clk(clk),
	   .rst_n(rst_n),
	
	//---------- SLAVE REG ------------
	
	//wishbone slave ports
	   .reg_wbs_adr_i(s1_adr_o),//i
	   .reg_wbs_dat_i(s1_dat_o),//i
	   .reg_wbs_dat_o(s1_dat_i),//i
	   .reg_wbs_we_i(s1_we_o),//
	   .reg_wbs_sel_i(s1_sel_o),//
	   .reg_wbs_stb_i(s1_stb_o),//
	   .reg_wbs_cyc_i(s1_cyc_o),//
	   .reg_wbs_ack_o(s1_ack_i),//
	   .reg_wbs_err_o(s1_err_i),//
	
	   .reg_out(reg_out),	
	
	//------------------------------
	
	//-------- SLAVE MEM -----------
	
	//wishbone slave ports
	   .mem_wbs_adr_i(s0_adr_o),//
	   .mem_wbs_dat_i(s0_dat_o),//
	   .mem_wbs_dat_o(s0_dat_i),//
	   .mem_wbs_we_i(s0_we_o),//
	   .mem_wbs_sel_i(s0_sel_o),//
	   .mem_wbs_stb_i(s0_stb_o),//
	   .mem_wbs_cyc_i(s0_cyc_o),//
	   .mem_wbs_ack_o(s0_ack_i),//
	   .mem_wbs_err_o(s0_err_i),//
	
	//------------------------------
	
	//--------- SLAVE RAM -----------
	
	    .ram_adr_i(s2_adr_o),   // ADR_I() address         //
        .ram_dat_i(s2_dat_o),   // DAT_I() data in         //
        .ram_dat_o(s2_dat_i),   // DAT_O() data out
        .ram_we_i(s2_we_o),    // WE_I write enable input
        .ram_sel_i(s2_sel_o),   // SEL_I() select input
        .ram_stb_i(s2_stb_o),   // STB_I strobe input
        .ram_cyc_i(s2_cyc_o),   // CYC_I cycle input
        .ram_ack_o(s2_ack_i)   // ACK_O acknowledge output
    
	//------------------------------
    
    );

endmodule