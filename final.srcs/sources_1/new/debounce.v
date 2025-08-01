`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/13 18:51:51
// Design Name: 
// Module Name: debounce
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


module debounce(
    input clk,
    input rst,
    input button_in,
    output reg button_out
    );
    parameter DEBOUNCE_TIME = 20; 
    parameter CLK_FRE= 100000000;  
    parameter CNT = (CLK_FRE / 1000) * DEBOUNCE_TIME - 1;
    reg [19:0]cnt;
    reg state;
    always@(posedge clk or negedge rst)
    begin
        if (!rst)
            begin
                cnt<=0;
                state <=0;
                button_out<=0;
            end
       else
       begin
        if(button_in!=state)
            begin
                state<=button_in;
                cnt<=0;
            end
        else if(cnt<CNT)
            cnt<=cnt+1;
        else
            button_out<=state;
        end
    end
endmodule
