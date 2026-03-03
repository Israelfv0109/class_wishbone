`timescale 1ns/1ps

module tb_wishbone;

    localparam AW = 16;
    localparam DW = 32;

    logic clk;
    logic rst_n;

    // Signals master 0
    logic [AW-1:0] m0_cmd_addr;
    logic [DW-1:0] m0_cmd_wdata;
    logic          m0_cmd_we;
    logic          m0_cmd_valid;
    logic          m0_cmd_ready;
    logic [DW-1:0] m0_rsp_rdata;
    logic          m0_rsp_valid; 

    // Signals master 1
    logic [AW-1:0] m1_cmd_addr;
    logic [DW-1:0] m1_cmd_wdata;
    logic          m1_cmd_we;
    logic          m1_cmd_valid;
    logic          m1_cmd_ready;
    logic [DW-1:0] m1_rsp_rdata;
    logic          m1_rsp_valid;  

    // Signals slaves (S0=Mem, S1=Reg, S2=Ram)
    logic [DW-1:0] reg_out;
    logic [DW-1:0] read_data0, read_data1;

    // clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end
 
    // Instantation of modules
    wb_top #(
        .AW(AW), 
        .DW(DW)
    ) u_top (
        .clk(clk),
        .rst_n(rst_n),

        // ---- Master 0 ----
        .m0_cmd_addr(m0_cmd_addr),
        .m0_cmd_wdata(m0_cmd_wdata),
        .m0_cmd_we(m0_cmd_we),
        .m0_cmd_valid(m0_cmd_valid),
        .m0_cmd_ready(m0_cmd_ready),
        .m0_rsp_rdata(m0_rsp_rdata),
        .m0_rsp_valid(m0_rsp_valid),

        // ---- Master 1 ----
        .m1_cmd_addr(m1_cmd_addr),
        .m1_cmd_wdata(m1_cmd_wdata),
        .m1_cmd_we(m1_cmd_we),
        .m1_cmd_valid(m1_cmd_valid),
        .m1_cmd_ready(m1_cmd_ready),
        .m1_rsp_rdata(m1_rsp_rdata),
        .m1_rsp_valid(m1_rsp_valid),

        .reg_out(reg_out)
    );

    // Tasks masters
    task automatic m0_write(input logic [AW-1:0] addr, input logic [DW-1:0] data);
        @(posedge clk); 
        while (!m0_cmd_ready) @(posedge clk);
        m0_cmd_addr  <= addr; 
        m0_cmd_wdata <= data; 
        m0_cmd_we    <= 1'b1; 
        m0_cmd_valid <= 1'b1;
        @(posedge clk); 
        m0_cmd_valid <= 1'b0;
        while (!m0_rsp_valid) @(posedge clk);
    endtask
 
    task automatic m0_read(input logic [AW-1:0] addr, output logic [DW-1:0] data);
        @(posedge clk); 
        while (!m0_cmd_ready) @(posedge clk);
        m0_cmd_addr  <= addr; 
        m0_cmd_wdata <= '0; 
        m0_cmd_we    <= 1'b0; 
        m0_cmd_valid <= 1'b1;
        @(posedge clk); 
        m0_cmd_valid <= 1'b0;
        while (!m0_rsp_valid) @(posedge clk);
        data = m0_rsp_rdata;
    endtask

    task automatic m1_write(input logic [AW-1:0] addr, input logic [DW-1:0] data);
        @(posedge clk); 
        while (!m1_cmd_ready) @(posedge clk);
        m1_cmd_addr  <= addr; 
        m1_cmd_wdata <= data; 
        m1_cmd_we    <= 1'b1; 
        m1_cmd_valid <= 1'b1;
        @(posedge clk); 
        m1_cmd_valid <= 1'b0;
        while (!m1_rsp_valid) @(posedge clk);
    endtask
 
    task automatic m1_read(input logic [AW-1:0] addr, output logic [DW-1:0] data);
        @(posedge clk); 
        while (!m1_cmd_ready) @(posedge clk);
        m1_cmd_addr  <= addr; 
        m1_cmd_wdata <= '0; 
        m1_cmd_we    <= 1'b0; 
        m1_cmd_valid <= 1'b1;
        @(posedge clk); 
        m1_cmd_valid <= 1'b0;
        while (!m1_rsp_valid) @(posedge clk);
        data = m1_rsp_rdata;
    endtask

    // Test Cases
    initial begin
        m0_cmd_valid = 0; m0_cmd_we = 0; m0_cmd_addr = '0; m0_cmd_wdata = '0;
        m1_cmd_valid = 0; m1_cmd_we = 0; m1_cmd_addr = '0; m1_cmd_wdata = '0;
        
        rst_n = 0;
        #40ns rst_n = 1;
        #10ns;

        // TC 1 & 2: M0 escribe y lee S0 (MEM)
        m0_write(16'h0000, 32'hDEAD_BEEF);
        m0_read(16'h0000, read_data0);
        if (read_data0 == 32'hDEAD_BEEF) $display("TC 1 y 2 PASS: M0 escribio y leyo S0");
        else $error("TC 1 y 2 FAIL");

        // TC 3 & 4: M0 escribe y lee S1 (REG)
        m0_write(16'h1000, 32'hCAFE_BABE);
        m0_read(16'h1000, read_data0);
        if (read_data0 == 32'hCAFE_BABE) $display("TC 3 y 4 PASS: M0 escribio y leyo S1");
        else $error("TC 3 y 4 FAIL");

        // TC 5 & 6: M1 escribe y lee S0 (MEM)
        m1_write(16'h0004, 32'h1234_5678);
        m1_read(16'h0004, read_data1);
        if (read_data1 == 32'h1234_5678) $display("TC 5 y 6 PASS: M1 escribio y leyo S0");
        else $error("TC 5 y 6 FAIL");

        // TC 7: M1 escribe S1 (REG)
        m1_write(16'h1000, 32'hABCD_EF01);
        $display("TC 7 DONE: M1 escribio en S1");

        // TC 8: Escrituras simultáneas M0 y M1
        fork
            m0_write(16'h0008, 32'hAAAA_AAAA); // S0
            m1_write(16'h1000, 32'hBBBB_BBBB); // S1
        join
        $display("TC 8 DONE: Escrituras simultaneas completadas");

        // TC 9: Verificar escrituras simultáneas (Lectura secuencial)
        m0_read(16'h0008, read_data0);
        m1_read(16'h1000, read_data1);
        if (read_data0 == 32'hAAAA_AAAA && read_data1 == 32'hBBBB_BBBB) 
            $display("TC 9 PASS: Datos simultaneos escritos correctamente");
        else 
            $error("TC 9 FAIL");

        // TC 10: Lecturas simultáneas
        fork
            m0_read(16'h0000, read_data0); // Deberia leer DEAD_BEEF (TC 1)
            m1_read(16'h0004, read_data1); // Deberia leer 1234_5678 (TC 5)
        join
        if (read_data0 == 32'hDEAD_BEEF && read_data1 == 32'h1234_5678)
            $display("TC 10 PASS: Lecturas simultaneas correctas");
        else 
            $error("TC 10 FAIL");

        // TC 11: M0 escribe 4 palabras en RAM (S2)
        m0_write(16'h2000, 32'h0000_1111);
        m0_write(16'h2004, 32'h0000_2222);
        m0_write(16'h2008, 32'h0000_3333);
        m0_write(16'h200C, 32'h0000_4444);
        m0_read(16'h200C, read_data0);
        if (read_data0 == 32'h0000_4444) $display("TC 11 PASS: M0 escribio 4 datos seguidos en S2 (RAM)");
        else $error("TC 11 FAIL");

        // TC 12: M1 escribe 4 palabras en RAM (S2)
        m1_write(16'h2010, 32'h1111_0000);
        m1_write(16'h2014, 32'h2222_0000);
        m1_write(16'h2018, 32'h3333_0000);
        m1_write(16'h201C, 32'h4444_0000);
        m1_read(16'h2018, read_data1);
        if (read_data1 == 32'h3333_0000) $display("TC 12 PASS: M1 escribio 4 datos seguidos en S2 (RAM)");
        else $error("TC 12 FAIL");

        #40ns;
        $finish;
    end

endmodule