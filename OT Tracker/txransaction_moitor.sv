`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2026 10:52:01 PM
// Design Name: 
// Module Name: transaction_monitor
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


module transaction_monitor #(
    parameter int NUM_IDS = 4,
    parameter int TIMEOUT = 8,
    parameter int ID_W = (NUM_IDS > 1) ?
                        $clog2(NUM_IDS) : 1
)(
    input  logic clk,
    input  logic rst_n,

    // Transaction start
    input  logic start_valid,
    input  logic [ID_W-1:0] start_id,

    // Transaction completion
    input  logic complete_valid,
    input  logic [ID_W-1:0] complete_id,

    // Status outputs
    output logic [NUM_IDS-1:0] active,
    output logic [NUM_IDS-1:0] timeout_error,
    output logic protocol_error
);

localparam int  timeout_w = (TIMEOUT>1) ? $clog2(TIMEOUT): 1;
logic [timeout_w-1:0] timeout_cntr [NUM_IDS-1:0];
logic [ID_W-1:0] id_cntr [NUM_IDS-1:0];

integer i,t,k;
always_ff @(posedge clk, negedge rst_n)
begin
  if (~rst_n)
  begin
    for (i=0; i< NUM_IDS ; i=i+1)
     begin
       timeout_cntr[i] <= 'b0;
     end
    active <= 'b0;
    timeout_error <= 'b0;
    protocol_error <= 'b0;
  end
  else
  begin
    protocol_error <= 1'b0;
    timeout_error <= 'b0;
    if (start_valid)
    begin
      if(active[start_id] == 1'b0)
      begin
        timeout_cntr[start_id] <= 'b0;
        active[start_id] <= 1'b1;
      end
      else if (complete_valid==1 && complete_id == start_id)
      begin
        timeout_cntr[start_id] <= 'b0;
        active[start_id] <= 1'b1;
      end
      else
      begin
        protocol_error <= 1'b1;
      end
    end


    for(t=0; t<NUM_IDS ; t= t+1)
    begin
      if((active[t]==1'b1))
      begin
        if((complete_id == t) && (complete_valid==1))
        begin
          timeout_cntr[t] <= '0;
    if (start_valid && start_id == t)
        active[t] <= 1'b1;
    else
        active[t] <= 1'b0;        
        end
        else
        begin
        if (timeout_cntr[t] == TIMEOUT-1)
        begin
          timeout_error[t] <= 1'b1;
          active[t] <= 1'b0;
        end  
        else
          timeout_cntr[t] <=  timeout_cntr[t] + 1'b1;
      end
    end
    end
    
    for(k=0; k<NUM_IDS;k=k+1)
    begin
      if(active[k]==1'b0 && complete_id == k && complete_valid ==1'b1)
        protocol_error <= 1'b1;;
    end 

  end
end

endmodule
