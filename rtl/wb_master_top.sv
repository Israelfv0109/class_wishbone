`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/27/2026 06:11:58 PM
// Design Name: 
// Module Name: wb_master_top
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


module wb_master_top#(
    parameter AW = 16,
    parameter DW = 32
)(
    input logic clk,
    input logic rst_n,
    
    //-------MASTER 0 -----------------
    
    // ---- Command interface ----
    input  logic [AW-1:0]   m0_cmd_addr,
    input  logic [DW-1:0]   m0_cmd_wdata,
    input  logic            m0_cmd_we,
    input  logic            m0_cmd_valid,
    output logic            m0_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m0_rsp_rdata,
    output logic            m0_rsp_valid,
    
    
    // ---- Wishbone master port ----
    output logic [AW-1:0]  m0_wbm_adr_o,
    output logic [DW-1:0]  m0_wbm_dat_o,
    input  logic [DW-1:0]  m0_wbm_dat_i,
    output logic           m0_wbm_we_o,
    output logic [3:0]     m0_wbm_sel_o,
    output logic           m0_wbm_stb_o,
    output logic           m0_wbm_cyc_o,
    input  logic           m0_wbm_ack_i,
    input  logic           m0_wbm_err_i,
    
    //------------------------------------
    
    //-------MASTER 1 -----------------
    
    // ---- Command interface ----
    input  logic [AW-1:0]   m1_cmd_addr,
    input  logic [DW-1:0]   m1_cmd_wdata,
    input  logic            m1_cmd_we,
    input  logic            m1_cmd_valid,
    output logic            m1_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m1_rsp_rdata,
    output logic            m1_rsp_valid,

    // ---- Wishbone master port ----
    output logic [AW-1:0]   m1_wbm_adr_o,
    output logic [DW-1:0]   m1_wbm_dat_o,
    input  logic [DW-1:0]   m1_wbm_dat_i,
    output logic            m1_wbm_we_o,
    output logic [3:0]      m1_wbm_sel_o,
    output logic            m1_wbm_stb_o,
    output logic            m1_wbm_cyc_o,
    input  logic            m1_wbm_ack_i,
    input  logic            m1_wbm_err_i
    
    //------------------------------------
);

    

    wb_master #(.AW(AW), .DW(DW)) master_0 (
        .clk(clk),
        .rst_n(rst_n),
        .cmd_addr(m0_cmd_addr),
        .cmd_wdata(m0_cmd_wdata),
        .cmd_we(m0_cmd_we),
        .cmd_valid(m0_cmd_valid),
        .cmd_ready(m0_cmd_ready),
        .rsp_rdata(m0_rsp_rdata),
        .rsp_valid(m0_rsp_valid),    
        .wbm_adr_o(m0_wbm_adr_o),
        .wbm_dat_o(m0_wbm_dat_o),
        .wbm_dat_i(m0_wbm_dat_i),
        .wbm_we_o(m0_wbm_we_o),
        .wbm_sel_o(m0_wbm_sel_o),
        .wbm_stb_o(m0_wbm_stb_o),
        .wbm_cyc_o(m0_wbm_cyc_o),
        .wbm_ack_i(m0_wbm_ack_i),
        .wbm_err_i(m0_wbm_err_i)
        );
        
        
        wb_master#(.AW(AW), .DW(DW)) master_1 (
        .clk(clk),
        .rst_n(rst_n),
        .cmd_addr(m1_cmd_addr),
        .cmd_wdata(m1_cmd_wdata),
        .cmd_we(m1_cmd_we),
        .cmd_valid(m1_cmd_valid),
        .cmd_ready(m1_cmd_ready),
        .rsp_rdata(m1_rsp_rdata),
        .rsp_valid(m1_rsp_valid),
        .wbm_adr_o(m1_wbm_adr_o),
        .wbm_dat_o(m1_wbm_dat_o),
        .wbm_dat_i(m1_wbm_dat_i),
        .wbm_we_o(m1_wbm_we_o),
        .wbm_sel_o(m1_wbm_sel_o),
        .wbm_stb_o(m1_wbm_stb_o),
        .wbm_cyc_o(m1_wbm_cyc_o),
        .wbm_ack_i(m1_wbm_ack_i),
        .wbm_err_i(m1_wbm_err_i)   
    );


endmodule
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/27/2026 06:11:58 PM
// Design Name: 
// Module Name: wb_master_top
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


module wb_master_top#(
    parameter AW = 16,
    parameter DW = 32
)(
    input logic clk,
    input logic rst_n,
    
    //-------MASTER 0 -----------------
    
    // ---- Command interface ----
    input  logic [AW-1:0]   m0_cmd_addr,
    input  logic [DW-1:0]   m0_cmd_wdata,
    input  logic            m0_cmd_we,
    input  logic            m0_cmd_valid,
    output logic            m0_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m0_rsp_rdata,
    output logic            m0_rsp_valid,
    
    
    // ---- Wishbone master port ----
    output logic [AW-1:0]  m0_wbm_adr_o,
    output logic [DW-1:0]  m0_wbm_dat_o,
    input  logic [DW-1:0]  m0_wbm_dat_i,
    output logic           m0_wbm_we_o,
    output logic [3:0]     m0_wbm_sel_o,
    output logic           m0_wbm_stb_o,
    output logic           m0_wbm_cyc_o,
    input  logic           m0_wbm_ack_i,
    input  logic           m0_wbm_err_i,
    
    //------------------------------------
    
    //-------MASTER 1 -----------------
    
    // ---- Command interface ----
    input  logic [AW-1:0]   m1_cmd_addr,
    input  logic [DW-1:0]   m1_cmd_wdata,
    input  logic            m1_cmd_we,
    input  logic            m1_cmd_valid,
    output logic            m1_cmd_ready,

    // ---- Response interface ----
    output logic [DW-1:0]   m1_rsp_rdata,
    output logic            m1_rsp_valid,

    // ---- Wishbone master port ----
    output logic [AW-1:0]   m1_wbm_adr_o,
    output logic [DW-1:0]   m1_wbm_dat_o,
    input  logic [DW-1:0]   m1_wbm_dat_i,
    output logic            m1_wbm_we_o,
    output logic [3:0]      m1_wbm_sel_o,
    output logic            m1_wbm_stb_o,
    output logic            m1_wbm_cyc_o,
    input  logic            m1_wbm_ack_i,
    input  logic            m1_wbm_err_i
    
    //------------------------------------
);

    

    wb_master #(.AW(AW), .DW(DW)) master_0 (
        .clk(clk),
        .rst_n(rst_n),
        .cmd_addr(m0_cmd_addr),
        .cmd_wdata(m0_cmd_wdata),
        .cmd_we(m0_cmd_we),
        .cmd_valid(m0_cmd_valid),
        .cmd_ready(m0_cmd_ready),
        .rsp_rdata(m0_rsp_rdata),
        .rsp_valid(m0_rsp_valid),    
        .wbm_adr_o(m0_wbm_adr_o),
        .wbm_dat_o(m0_wbm_dat_o),
        .wbm_dat_i(m0_wbm_dat_i),
        .wbm_we_o(m0_wbm_we_o),
        .wbm_sel_o(m0_wbm_sel_o),
        .wbm_stb_o(m0_wbm_stb_o),
        .wbm_cyc_o(m0_wbm_cyc_o),
        .wbm_ack_i(m0_wbm_ack_i),
        .wbm_err_i(m0_wbm_err_i)
        );
        
        
        wb_master#(.AW(AW), .DW(DW)) master_1 (
        .clk(clk),
        .rst_n(rst_n),
        .cmd_addr(m1_cmd_addr),
        .cmd_wdata(m1_cmd_wdata),
        .cmd_we(m1_cmd_we),
        .cmd_valid(m1_cmd_valid),
        .cmd_ready(m1_cmd_ready),
        .rsp_rdata(m1_rsp_rdata),
        .rsp_valid(m1_rsp_valid),
        .wbm_adr_o(m1_wbm_adr_o),
        .wbm_dat_o(m1_wbm_dat_o),
        .wbm_dat_i(m1_wbm_dat_i),
        .wbm_we_o(m1_wbm_we_o),
        .wbm_sel_o(m1_wbm_sel_o),
        .wbm_stb_o(m1_wbm_stb_o),
        .wbm_cyc_o(m1_wbm_cyc_o),
        .wbm_ack_i(m1_wbm_ack_i),
        .wbm_err_i(m1_wbm_err_i)   
    );


endmodule
