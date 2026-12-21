`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2026 07:49:58 PM
// Design Name: 
// Module Name: window_accumulator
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


module window_accumulator #(
    parameter int WINDOW_SIZE = 4,
    parameter int DATA_W = 8,
    parameter int SUM_W = DATA_W + $clog2(WINDOW_SIZE),
    parameter int COUNT_W = $clog2(WINDOW_SIZE + 1)
)(
    input  logic                 clk,
    input  logic                 rst_n,

    input  logic [DATA_W-1:0]    data_in,
    input  logic                 data_valid,
    input  logic [DATA_W-1:0]    threshold,

    output logic [SUM_W-1:0]     sum_out,
    output logic [DATA_W-1:0]    max_out,
    output logic [COUNT_W-1:0]   above_count,
    output logic                 result_valid
);

logic [SUM_W-1:0] sum_reg; 
logic [DATA_W-1:0] max_val_reg;
logic [COUNT_W-1:0] above_count_reg;
logic [DATA_W-1:0] data_in_reg;
logic [COUNT_W-1:0] cntr;
always_ff @(posedge clk, negedge rst_n)
begin
  if (~rst_n)
  begin
    sum_reg <= 'b0;
    max_val_reg <=  'b0;
    above_count_reg <=  'b0;
    data_in_reg <= 'b0;
    cntr <= '0;
    
    sum_out         <= '0;
    max_out         <= '0;
    above_count     <= '0;
    result_valid    <= 1'b0;
  end
  else
  begin
  result_valid <= 1'b0;
    if (data_valid && (cntr == 0))    
    begin
      cntr = WINDOW_SIZE-1;
      sum_reg <= data_in;
      max_val_reg <= data_in ;
      if (data_in > threshold)
        above_count_reg <= 1'b1;
      else
        above_count_reg <= 1'b0;
    end
    else if(data_valid && (cntr > 1))
    begin
      cntr = cntr -1'b1;
      sum_reg <= sum_reg + data_in;
      if ( data_in > max_val_reg)
        max_val_reg <= data_in ;
      else
        max_val_reg <= max_val_reg;
      if (data_in > threshold)
        above_count_reg <= above_count_reg + 1'b1;    
    end
    else if(data_valid && (cntr ==1))
    begin
      result_valid <= 1'b1 ;
      cntr = cntr -1'b1;
      sum_reg <= sum_reg + data_in;
      if ( data_in > max_val_reg)
      begin
        max_val_reg <= data_in ;
        max_out <= data_in;
      end
      else
      begin
        max_val_reg <= max_val_reg;
        max_out <= max_val_reg;
      end
      if (data_in > threshold)
      begin
        above_count_reg <= above_count_reg + 1'b1;
        above_count <= above_count_reg +1'b1;
      end
      else
        above_count <= above_count_reg;
        
      sum_out <= sum_reg + data_in;
    end 
  end
end

endmodule
