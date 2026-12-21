`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2026 03:02:36 PM
// Design Name: 
// Module Name: packet_validator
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


module packet_validator(
    input  logic       clk,
    input  logic       rst_n,

    input  logic [7:0] data_in,
    input  logic       data_valid,
    input  logic       sop,
    input  logic       eop,

    output logic       packet_done,
    output logic       packet_error
);

logic [7:0] cntr ;
logic packet_active; 
always_ff @(posedge clk, negedge rst_n)
begin
  if (~rst_n)
   begin
   packet_done <= 'b0;
   packet_error <= 'b0;
   cntr <= 8'b0;
   packet_active <= 1'b0; 
   end  
  else
   begin
     if (sop && data_valid)
     begin
     cntr <= data_in;
     if (eop)
     begin
        packet_done <= 1'b1;
        packet_active <= 1'b0;
        if (data_in == 8'b0)
            packet_error <= 1'b0;
        else
            packet_error <= 1'b1;
    end
    else
    begin
        packet_active <= 1'b1;
        packet_done <= 1'b0;
        packet_error <= 1'b0;
    end
     end
     else if (data_valid && eop && packet_active)
       begin
       packet_active <= 1'b0;     // UPDATE 6
         if (cntr == 8'd1)
         begin
           packet_done <= 1'b1;
           packet_error <= 1'b0;
           //cntr <= 8'b0;
         end
         else  // cntr not equal 1
         begin
         packet_done <= 1'b1;
         packet_error <= 1'b1;
         end
       end
     else if (data_valid && packet_active)
         begin
         if (cntr > 8'd0)
           cntr <= cntr - 1'b1;
         packet_done <= 1'b0;
         packet_error <= 1'b0;
         end
     else
         begin
         cntr <= cntr;
         packet_done <= 1'b0;
         packet_error <= 1'b0;
         end
     end  
end

endmodule
