`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/27/2026 06:50:34 PM
// Design Name: 
// Module Name: wb_slaves_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module wb_slaves_top#(
    parameter AW = 16,
    parameter DW = 32,
    parameter DEPTH = 1024,
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 16,
    parameter SELECT_WIDTH = (DATA_WIDTH/8)
)(
    input logic clk,
	input logic rst_n,
	
	//---------- SLAVE REG ------------
	
	//wishbone slave ports
	input logic  [AW - 1:0] reg_wbs_adr_i,//i
	input logic  [DW - 1:0] reg_wbs_dat_i,//i
	output logic [DW - 1:0] reg_wbs_dat_o,//i
	input logic  reg_wbs_we_i,//
	input logic  [SELECT_WIDTH - 1:0] reg_wbs_sel_i,//
	input logic  reg_wbs_stb_i,//
	input logic  reg_wbs_cyc_i,//
	output logic reg_wbs_ack_o,//
	output logic reg_wbs_err_o,//
	
	output logic [DW - 1:0] reg_out,	
	
	//------------------------------
	
	//-------- SLAVE MEM -----------
	
	//wishbone slave ports
	input logic  [AW - 1:0] mem_wbs_adr_i,//
	input logic  [DW - 1:0] mem_wbs_dat_i,//
	output logic [DW - 1:0] mem_wbs_dat_o,//
	input logic  mem_wbs_we_i,//
	input logic  [SELECT_WIDTH - 1:0] mem_wbs_sel_i,//
	input logic  mem_wbs_stb_i,//
	input logic  mem_wbs_cyc_i,//
	output logic mem_wbs_ack_o,//
	output logic mem_wbs_err_o,//
	
	//------------------------------
	
	//--------- SLAVE RAM -----------
	
	input logic [ADDR_WIDTH-1:0]   ram_adr_i,   // ADR_I() address         //
    input logic [DATA_WIDTH-1:0]   ram_dat_i,   // DAT_I() data in         //
    output logic [DATA_WIDTH-1:0]  ram_dat_o,   // DAT_O() data out
    input logic                    ram_we_i,    // WE_I write enable input
    input logic [SELECT_WIDTH-1:0] ram_sel_i,   // SEL_I() select input
    input logic                    ram_stb_i,   // STB_I strobe input
    input logic                    ram_cyc_i,   // CYC_I cycle input
    output logic                   ram_ack_o   // ACK_O acknowledge output
    
	//------------------------------
    );
    
    wb_reg #(.AW(AW), .DW(DW)) wb_reg_top(
       .clk(clk),
	   .rst_n(rst_n),
	   .wbs_adr_i(reg_wbs_adr_i),
	   .wbs_dat_i(reg_wbs_dat_i),
	   .wbs_dat_o(reg_wbs_dat_o),
	   .wbs_we_i(reg_wbs_we_i),
	   .wbs_sel_i(reg_wbs_sel_i),
	   .wbs_stb_i(reg_wbs_stb_i),
	   .wbs_cyc_i(reg_wbs_cyc_i),
	   .wbs_ack_o(reg_wbs_ack_o),
	   .wbs_err_o(reg_wbs_err_o),
	   .reg_out(reg_out)	
    );
    
    wb_mem #(.AW(AW), .DW(DW), .DEPTH(DEPTH)) wb_mem_top(
       .clk(clk),
	   .rst_n(rst_n),
	   .wbs_adr_i(mem_wbs_adr_i),
	   .wbs_dat_i(mem_wbs_dat_i),
	   .wbs_dat_o(mem_wbs_dat_o),
	   .wbs_we_i(mem_wbs_we_i),
	   .wbs_sel_i(mem_wbs_sel_i),
	   .wbs_stb_i(mem_wbs_stb_i),
	   .wbs_cyc_i(mem_wbs_cyc_i),
	   .wbs_ack_o(mem_wbs_ack_o),
	   .wbs_err_o(mem_wbs_err_o)
    );
    
    wb_ram #(.DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH), .SELECT_WIDTH(SELECT_WIDTH)) wb_ram_top (
		.clk(clk),
        .adr_i(ram_adr_i), 
        .dat_i(ram_dat_i),  
        .dat_o(ram_dat_o),  
        .we_i(ram_we_i),    
        .sel_i(ram_sel_i),   
        .stb_i(ram_stb_i),   
        .ack_o(ram_ack_o),   
        .cyc_i(ram_cyc_i)
    );
    
endmodule
