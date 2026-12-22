`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2026 09:10:32 PM
// Design Name: 
// Module Name: streaming_fifo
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


module streaming_fifo #(
    parameter int DATA_W = 8,
    parameter int DEPTH = 4,
    parameter int COUNT_W = $clog2(DEPTH + 1)
)(
    input  logic                 clk,
    input  logic                 rst_n,

    // Input interface
    input  logic [DATA_W-1:0]    in_data,
    input  logic                 in_valid,
    output logic                 in_ready,

    // Output interface
    output logic [DATA_W-1:0]    out_data,
    output logic                 out_valid,
    input  logic                 out_ready,

    // Status
    output logic [COUNT_W-1:0]   occupancy
);

logic [DATA_W-1:0] fifo_mem [DEPTH-1:0];
logic fifo_full, fifo_empty ;
logic [COUNT_W:0] wr_ptr;
logic [COUNT_W:0] rd_ptr;

assign fifo_empty =(rd_ptr == wr_ptr ? 1'b1: 1'b0);
assign fifo_full = ((rd_ptr[COUNT_W]== ~wr_ptr[COUNT_W])&& (rd_ptr[COUNT_W-1:0]== wr_ptr[COUNT_W-1:0])? 1'b1: 1'b0); 


always_comb
begin
  if (fifo_full)
    begin
      if (out_ready)
        in_ready = 1'b1;
      else
        in_ready =1'b0;
    end
  else
    begin
      in_ready = 1'b1;
    end
end

always_ff @(posedge clk, negedge rst_n)
begin
  if(~rst_n)
  begin
    wr_ptr    <= 'b0;
    rd_ptr    <= 'b0;
    out_valid <= 1'b0;
    out_data <= 'b0;
  end
  else
    begin
    out_valid <= 1'b0;
    out_data <= 'b0;
    //if (in_valid && in_ready && !fifo_full)
    if (in_valid && in_ready)
    begin
      //if (!fifo_full)
      //begin
        fifo_mem[wr_ptr[COUNT_W-1:0]] <= in_data;
        if (wr_ptr[COUNT_W-1:0] == DEPTH-1)
        begin
        wr_ptr[COUNT_W-1:0] <= '0;
        wr_ptr[COUNT_W]     <= ~wr_ptr[COUNT_W];
        end
        else
        begin
        wr_ptr[COUNT_W-1:0] <= wr_ptr[COUNT_W-1:0] + 1'b1;
        end      
      //end
    end
    
    if(out_ready)
    begin
      if(!fifo_empty)
      begin
      out_data <= fifo_mem [rd_ptr[COUNT_W-1:0]];
      out_valid <= 1'b1;
      if (rd_ptr[COUNT_W-1:0] == DEPTH-1)
      begin
      rd_ptr[COUNT_W-1:0] <= '0;
      rd_ptr[COUNT_W]     <= ~rd_ptr[COUNT_W];
      end
      else
      begin
      rd_ptr[COUNT_W-1:0] <= rd_ptr[COUNT_W-1:0] + 1'b1;
      end
      end
    end
    end
  end
  
assign occupancy =
    (wr_ptr[COUNT_W] == rd_ptr[COUNT_W]) ?
    (wr_ptr[COUNT_W-1:0] - rd_ptr[COUNT_W-1:0]) :
    (DEPTH - rd_ptr[COUNT_W-1:0] + wr_ptr[COUNT_W-1:0]);
endmodule
