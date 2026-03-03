`timescale 1ns/1ps


module wb_reg #(
	parameter AW = 16,
	parameter DW = 32
)(
	input logic clk,
	input logic rst_n,
	
	//wishbone slave ports
	input logic  [AW - 1:0] wbs_adr_i,
	input logic  [DW - 1:0] wbs_dat_i,
	output logic [DW - 1:0] wbs_dat_o,
	input logic  wbs_we_i,
	input logic  wbs_sel_i,
	input logic  wbs_stb_i,
	input logic  wbs_cyc_i,
	output logic wbs_ack_o,
	output logic wbs_err_o,

	output logic [DW - 1:0] reg_out	
);
	logic [DW - 1:0] reg_data;

	always_ff@(posedge clk or negedge rst_n)begin
		if(!rst_n)begin
			wbs_ack_o <= 1'b0;
			wbs_dat_o <= '0;
			reg_data  <= '0;
		end else begin
			wbs_ack_o <= 1'b0;
			if(wbs_cyc_i && wbs_stb_i && !wbs_ack_o)begin
				wbs_ack_o <= 1'b1;

				if(wbs_we_i)begin
					reg_data <= wbs_dat_i;
				end else begin
					wbs_dat_o <= reg_data;
				end
			end
		end
	end

	assign wbs_err_o = 1'b0;
	assign reg_out   = reg_data;

endmodule