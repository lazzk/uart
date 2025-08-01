`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/10 18:54:47
// Design Name: 
// Module Name: uart_tx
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


module uart_tx
#(
    parameter CLK_FRE = 100,
    parameter DATA_WIDTH = 8,
    parameter PARITY_ON =0,
    parameter PARITY_TYPE =0,
    parameter BAUD_RATE =115200
)
(
    input clk,
    input rst,
    input  [DATA_WIDTH-1:0] tx_data,
    input data_valid,
    output reg o_uart_tx,
    output reg tx_done
    );
        reg [2:0] cur_state;
        reg [2:0] next_state;
        localparam STATE_FREE =3'b000;
        localparam STATE_START =3'b001;
        localparam STATE_DATA =3'b011;
        localparam STATE_PARITY =3'b100;
        localparam STATE_END =3'b101;
        
        localparam BPS_T =CLK_FRE *1000000 / BAUD_RATE;
        
        reg baud_valid;
        reg [15:0] baud_cnt;
        reg baud_pulse;
        reg [3:0] tx_cnt;
        
        always@(posedge clk or negedge rst)
            begin
                if(!rst)
                    baud_cnt <=0;
                else if(!baud_valid)
                    baud_cnt <=0;
                else if(baud_cnt==BPS_T-1)
                    baud_cnt <=0;
                else
                    baud_cnt <=baud_cnt+1;
            end
                always@(posedge clk or negedge rst)
                    begin
                        if(!rst)
                            baud_pulse <=0;
                        else if(baud_cnt ==BPS_T/2-1)
                            baud_pulse <=1;
                        else
                            baud_pulse <=0;
                    end
                always@(posedge clk or negedge rst)
                    begin
                        if(!rst)
                            cur_state <=STATE_FREE;
                        else if(!baud_valid)
                            cur_state <=STATE_FREE;
                        else if(baud_valid && baud_cnt ==0)
                            cur_state <=next_state;
                    end
                always@(*)
                    begin
                        case(cur_state)
                            STATE_FREE: next_state<=STATE_START;
                            STATE_START:next_state<=STATE_DATA;
                            STATE_DATA:
                                if (tx_cnt ==DATA_WIDTH)
                                    begin
                                        if(PARITY_ON == 0)
                                            next_state <= STATE_END;
                                        else
                                            next_state <= STATE_PARITY;
                                    end
                                else
                                    begin
                                        next_state <= STATE_DATA;
                                    end
                            STATE_PARITY:next_state <= STATE_END;
                            STATE_END: next_state <= STATE_FREE;
                            default:;
                        endcase
                    end
        reg [DATA_WIDTH-1 : 0]  r_data_tx;
        reg parity_check;
        always@(posedge clk or negedge rst)
            begin
                if(!rst)
                    begin
                        baud_valid <=0;
                        r_data_tx <=0;
                        o_uart_tx <=1;
                        tx_cnt <=0;
                        parity_check <=0;
                        tx_done<=0;
                    end
                else 
                    case(cur_state)
                        STATE_FREE:begin
                            o_uart_tx <=1;
                            tx_done<=0;
                            tx_cnt <=0;
                            parity_check <=0;
                            if(data_valid)
                                begin
                                    baud_valid <=1;
                                    r_data_tx <= tx_data;
                                end
                            end
                        STATE_START:begin
                            if(baud_pulse)
                                o_uart_tx <=0;
                            end
                        STATE_DATA:begin
                            if(baud_pulse)
                                begin
                                    tx_cnt <=tx_cnt+1;
                                    o_uart_tx <=r_data_tx[0];
                                    parity_check <= parity_check + r_data_tx[0];
                                    r_data_tx <= {1'b0,r_data_tx[DATA_WIDTH-1:1]};
                                end
                            end
                        STATE_PARITY:begin
                                if(baud_pulse)
                                    begin
                                        if(PARITY_TYPE == 1)
                                            o_uart_tx <=parity_check;
                                        else
                                            o_uart_tx <= parity_check+1'b1;
                                     end
                            end
                        STATE_END:begin
                                if(baud_pulse)
                                    begin
                                        o_uart_tx <=1;
                                    end
                                if(baud_cnt)
                                begin
                                    tx_done<=1;
                                    baud_valid<=0;
                                end
                             end
                         default:;
                     endcase
             end
endmodule
