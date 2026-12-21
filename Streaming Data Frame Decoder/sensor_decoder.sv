`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2026 06:46:13 PM
// Design Name: 
// Module Name: sensor_decoder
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


module sensor_decoder #(
    parameter logic [7:0] TARGET_ID = 8'h05
)(
    input  logic        clk,
    input  logic        rst_n,

    input  logic [7:0]  data_in,
    input  logic        data_valid,

    output logic [15:0] sensor_data,
    output logic        sensor_valid,
    output logic        checksum_error
);

logic [7:0] sensor_id_reg, msb_reg, lsb_reg, expected_checksum_reg, calculated_checksum_reg;
logic [1:0] cntr;
always_ff @(posedge clk, negedge rst_n)
begin
  if(~rst_n)
  begin
    sensor_id_reg <= 8'b0;
    msb_reg <= 8'b0;
    lsb_reg <= 8'b0;
    cntr <= 1'b0;
    checksum_error <= 1'b0;
    sensor_valid <= 1'b0;
    sensor_data <= 1'b0;
  end
  else
  begin
  checksum_error <= 1'b0;
  checksum_error <= 1'b0;
  sensor_valid   <= 1'b0;
    if (data_valid  && cntr==2'b00)
    begin
      sensor_id_reg <= data_in;
      cntr <= 2'b01;
    end
    else if (data_valid && cntr==2'b01)
    begin
      msb_reg <= data_in;
      cntr <= 2'b10;
    end
     else if (data_valid  && cntr==2'b10)
    begin
      lsb_reg <= data_in;
      cntr <= 2'b11;
    end
     else if (data_valid && cntr==2'b11)
    begin
      expected_checksum_reg <= data_in;
      cntr <= 2'b00;
      calculated_checksum_reg <= sensor_id_reg ^ msb_reg ^ lsb_reg;
      if (data_in == (sensor_id_reg ^ msb_reg ^ lsb_reg))
      begin
          checksum_error <= 1'b0;
          if (TARGET_ID==sensor_id_reg)
          begin
          sensor_valid <= 1'b1;
          sensor_data <= {msb_reg, lsb_reg};
          end 
      end 
      else
      begin
        checksum_error <= 1'b1;
        sensor_valid <= 1'b0;
        //sensor_data <= 16'b0;
      end
    end
     else
    begin
      sensor_id_reg <= sensor_id_reg;
      msb_reg <= msb_reg;
      lsb_reg <= lsb_reg;
      cntr <= cntr;     
    end           
  end
end


endmodule
