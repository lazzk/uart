`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/02 20:32:25
// Design Name: 
// Module Name: uart_lp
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


module uart_lp(
    input clk,
    input rst,
    input uart_rx,
    output uart_tx,
    output o_parity,
    input button,
    input [3:0] sw,
    output reg [6:0]dit,
    output [1:0] an,
    output reg [1:0]sel
    );
    localparam DATA_WIDTH = 8;
    localparam BPS = 115200;
    localparam PARITY_TYPE = 1;
    localparam PARITY_ON = 0;
    wire w_rx_done;
    wire [DATA_WIDTH-1:0] w_data;
    wire dbc_btn;
    wire btn_up_edge;
    reg [DATA_WIDTH-1:0] tx_data_reg;
    reg send_request;
    wire tx_done;
    assign an=2'b11;
    uart_rx
    #(
        .CLK_FRE(100),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_ON(PARITY_ON),
        .PARITY_TYPE(PARITY_TYPE),
        .BAUD_RATE(BPS)
    )u_uart_rx
    (
        .clk(clk),
        .rst(rst),
        .uart_rx(uart_rx),
        .o_uart_data(w_data),
        .o_parity(o_parity),
        .r_rx_done(w_rx_done)
    );
    uart_tx
    #(
        .CLK_FRE(100),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_ON(PARITY_ON),
        .PARITY_TYPE(PARITY_TYPE),
        .BAUD_RATE(BPS)
    )u_uart_tx
    (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data_reg),
        .data_valid(send_request),
        .o_uart_tx(uart_tx),
        .tx_done(tx_done)
    );
    debounce u0(
    .clk(clk),
    .rst(rst),
    .button_in(button),
    .button_out(dbc_btn)
    );
    reg [31:0]cnt;
    always@(posedge clk or negedge rst)
    begin
        if (!rst)
        begin
            cnt<=0;
            sel<=2'b01;
            end
        else if (cnt==1000000)
        begin
            cnt<=0;
            sel<=~sel;
            end
        else
            cnt<=cnt+1;
    end
    reg [7:0] display_data;
    always @(posedge clk or negedge rst) begin
        if (!rst)begin
        display_data <= 8'h00;
        end
        else if (w_rx_done)begin
         display_data <= w_data; // 锁存新数据
         end
end

    always@(posedge clk or negedge rst)
    begin
    if(!rst)
        dit<=7'b1111111;
    else
    begin
        case(sel)
            2'b10:
            begin
            case (display_data[3:0])
            4'h0: dit <= 7'b1000000; // 0
            4'h1: dit <= 7'b1111001; // 1
            4'h2: dit <= 7'b0100100; // 2
            4'h3: dit <= 7'b0110000; // 3
            4'h4: dit <= 7'b0011001; // 4
            4'h5: dit <= 7'b0010010; // 5
            4'h6: dit <= 7'b0000010; // 6
            4'h7: dit <= 7'b1111000; // 7
            4'h8: dit <= 7'b0000000; // 8
            4'h9: dit <= 7'b0010000; // 9
            4'hA: dit <= 7'b0001000; // A
            4'hB: dit <= 7'b0000011; // B
            4'hC: dit <= 7'b1000110; // C
            4'hD: dit <= 7'b0100001; // D
            4'hE: dit <= 7'b0000110; // E
            4'hF: dit <= 7'b0001110; // F
            default: dit <= 7'b1111111; 
            endcase
            end
            2'b01:
            begin
            case (display_data[7:4])
                4'h0: dit <= 7'b1000000; // 0
                4'h1: dit <= 7'b1111001; // 1
                4'h2: dit <= 7'b0100100; // 2
                4'h3: dit <= 7'b0110000; // 3
                4'h4: dit <= 7'b0011001; // 4
                4'h5: dit <= 7'b0010010; // 5
                4'h6: dit <= 7'b0000010; // 6
                4'h7: dit <= 7'b1111000; // 7
                4'h8: dit <= 7'b0000000; // 8
                4'h9: dit <= 7'b0010000; // 9
                4'hA: dit <= 7'b0001000; // A
                4'hB: dit <= 7'b0000011; // B
                4'hC: dit <= 7'b1000110; // C
                4'hD: dit <= 7'b0100001; // D
                4'hE: dit <= 7'b0000110; // E
                4'hF: dit <= 7'b0001110; // F
                default: dit <= 7'b1111111; 
            endcase
            end
            default:dit<=7'b1111111;
            endcase
            end
    end
reg sending;
    reg [3:0] sw_prev;  // 保存sw的前一状态
    reg send_once;      // 发送一次的标志
    
    always @(posedge clk or negedge rst)
    begin
        if (!rst)
        begin
            sw_prev <= 4'b0;
            send_once <= 1'b0;
            tx_data_reg <= 4'b0;
            send_request <= 1'b0;
            sending <= 1'b0;
        end
        else
        begin
            // 检测sw的上升沿（从0变为非0）
            sw_prev <= sw;
            send_once <= (sw_prev == 4'b0 && sw != 4'b0) ? 1'b1 : 1'b0;
            
            // 仅在上升沿且发送完成时触发发送
            if (send_once && !tx_done)
            begin
                tx_data_reg <= sw;
                send_request <= 1'b1;
                sending <= 1'b1;
            end
            else if (tx_done)  // 发送完成后重置
            begin
                send_request <= 1'b0;
                sending <= 1'b0;
            end
        end
    end
endmodule
