`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/15 21:34:03
// Design Name: 
// Module Name: uart_test_bench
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


module uart_test_bench(

    );
    reg clk;
    reg rst;
    reg uart_in;
    wire uart_out;
    wire parity;
    reg [3:0]sw;
    wire [6:0]dit;
    wire [1:0]sel;
    reg button;
    reg [7:0]data =8'h1F;
    localparam TIME =8680;
    uart_lp u0(.clk(clk),.rst(rst),.uart_rx(uart_in),.uart_tx(uart_out),.o_parity(parity),.button(button),.sw(sw),.dit(dit),.sel(sel));
    always #5 clk=~clk;
    initial
    begin
    clk<=0;
    rst<=0;
    #TIME
    uart_in<=1;
    rst<=1;
    #TIME
    uart_in=0;
    #TIME
    uart_in=data[0];
    #TIME
    uart_in=data[1];
    #TIME
    uart_in=data[2];
    #TIME
    uart_in=data[3];
    #TIME
    uart_in=data[4];
    #TIME
    uart_in =data[5];
    #TIME
    uart_in=data[6];
    #TIME
    uart_in=data[7];
    #TIME
    uart_in=1;
    #TIME
    uart_in=1;
    #200000
    sw=0;
    #100000
    sw=3;
    end
    
endmodule
