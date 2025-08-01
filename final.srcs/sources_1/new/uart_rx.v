`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/02 21:45:38
// Design Name: 
// Module Name: uart_rx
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


module uart_rx
#(
        parameter CLK_FRE = 100,
        parameter DATA_WIDTH = 8,
        parameter PARITY_ON = 0,
        parameter PARITY_TYPE = 0,
        parameter BAUD_RATE = 115200
    )
(
    input clk,
    input rst,
    input uart_rx,
    output reg [DATA_WIDTH-1 : 0] o_uart_data,
    output reg o_parity,
    output reg r_rx_done
    );
    reg sync_uart_rx;
    always @(posedge clk or negedge rst)
        begin
            if (!rst)
                sync_uart_rx <= 1'b1;
            else
                sync_uart_rx <= uart_rx;
        end
    reg [4:0] flag_start;
    wire r_start;
    always @(posedge clk or negedge rst)
        begin
            if(!rst)
                flag_start <= 5'b11111;
            else
                flag_start <= {flag_start[3:0],sync_uart_rx};
	end
    reg [2:0] rx_cur_state;
    reg [2:0] rx_next_state;
    
    localparam STATE_FREE =3'b000;
    localparam STATE_START =3'b001;
    localparam STATE_DATA =3'b011;
    localparam STATE_PARITY =3'b100;
    localparam STATE_END =3'b101;

    localparam BPS_T =CLK_FRE* 1000000 /BAUD_RATE;
    
    reg baud_valid;
    reg [15:0] baud_cnt;
    reg baud_pulse;

    reg [3:0] rcv_cnt;

    always@(posedge clk or negedge rst)
	begin
		if (!rst)
			baud_cnt <=0;
		else if (!baud_valid)
			baud_cnt <=0;
		else if (baud_cnt ==BPS_T-1)
			baud_cnt <=0;
		else 
			baud_cnt <=baud_cnt+1;
	end

always @(posedge clk or negedge rst)
	begin
		if (!rst)
			baud_pulse <=0;
		else if (baud_cnt ==BPS_T/2-1)
			baud_pulse <=1;
		else
			baud_pulse <=0;
	end
//×´Ì¬×ª»»
always @(posedge clk or negedge rst)
	begin
		if(!rst)
			rx_cur_state <=STATE_FREE;
		else if (!baud_valid)
			rx_cur_state <=STATE_FREE;
		else if (baud_valid && baud_cnt ==0)
			rx_cur_state <=rx_next_state;
	end

always @(*)
	begin
		case(rx_cur_state)
			STATE_FREE: rx_next_state <=STATE_START;
			STATE_START: rx_next_state <=STATE_DATA;
			STATE_DATA:
				if(rcv_cnt == DATA_WIDTH)
					begin
						if (PARITY_ON == 0)
							rx_next_state <=STATE_END;
						else
							rx_next_state <=STATE_PARITY;
					end
				else
					begin
						rx_next_state <=STATE_DATA;
					end
			STATE_PARITY: rx_next_state <=STATE_END;
			STATE_END:	rx_next_state <=STATE_FREE;
			default:;
		endcase
	end

reg[DATA_WIDTH-1 :0] rcv_data;
reg rx_parity_check;

always@(posedge clk or negedge rst)
	begin
		if (!rst)
			begin
				baud_valid <= 0;
				rcv_data <=0;
				rx_parity_check <=0;
				o_parity <=0;
				o_uart_data <=0;
				rcv_cnt <=0;
				r_rx_done <=0;
		    end
		else 
		  case(rx_cur_state)
		      STATE_FREE:begin
		          rcv_cnt <=0;
		          rcv_data <=0;    
		          rx_parity_check <=0;
		          r_rx_done <=0;
		          if (flag_start == 5'b00000)
		              baud_valid <=1;
		          end
		      STATE_START:begin
		          if (baud_pulse && sync_uart_rx)
		              baud_valid <=0;
		          end
		      STATE_DATA:begin
		          if (baud_pulse)
		          begin
		              rcv_data <={sync_uart_rx,rcv_data[DATA_WIDTH-1:1]};
		              rcv_cnt <=rcv_cnt+1;
		              rx_parity_check <=rx_parity_check+sync_uart_rx;
		          end
		      end
		      STATE_PARITY:begin
		          if(baud_pulse)
		              begin
		                  if((rx_parity_check+sync_uart_rx) == PARITY_TYPE)
		                      o_parity <=1;
		                  else
		                      o_parity <=0;
		              end
		          else
		              o_parity <=o_parity;
		      end
		  STATE_END:begin
		      if(baud_pulse)
		          begin
		              if(PARITY_ON==0 || o_parity)
		                  begin
		                      o_uart_data <=rcv_data;
		                      r_rx_done <=1;
		                  end
		              end
		      else
		          begin
		              r_rx_done <=0;
		          end
		          
		      if(baud_cnt == 0)
		          baud_valid <=0;
		  end
	   default:;
	   endcase
    end
endmodule
