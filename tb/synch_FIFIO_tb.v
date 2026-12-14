`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Jane Byun
// 
// Create Date: 12/13/2026 06:19:28 PM
// Design Name: 
// Module Name: sync_FIFO_tb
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


module sync_FIFO_tb;
    //can change depth to test other depths (number of words)
    parameter Depth=8;   
    parameter Width =16;
    
    //reg: driven by testbench
    //wire: driven by the FIFO
    reg clk;
    reg reset;
    reg [Width-1:0] din;
    wire [Width-1:0] dout; //output cannot connect to a reg
    wire empty;
    wire full;
    reg rd_en;
    reg wr_en;
    integer i;
    
    //count failures
    integer error = 0;
    
    //device under test
    //make sure names match for syncing to module 
    sync_FIFO #(
        .Depth(Depth),
        .Width(Width)
       )dut (
        .clk(clk),
        .reset(reset),
        .din(din),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .dout(dout),
        .empty(empty),
        .full(full)
       );
        
    //clock 10ns period = 100 MHz (same as the basys 3)
    initial clk =0;
    always #5 clk = ~clk;
    
    //write one word
    task write_word(input [Width-1:0] data);
        begin
            @(negedge clk);
            din = data;
            wr_en = 1;
            @(negedge clk);
            wr_en = 0;
       end
    endtask
    
    task read_word(output [Width-1:0] rd_data);
        begin
            @(negedge clk);
            wr_en = 0;
            rd_en = 1;
            @(negedge clk);
            rd_data = dout;
            rd_en = 0;
       end
    endtask
    
    always @(negedge clk) begin
        if(!reset) begin
            if (full == 1'b1 && empty == 1'b1) begin    
                $display("[%0t] ERROR: Both full and empty flags are 1", $time);
                error = error + 1;
                $finish;
            end
        end
    end
      
    //main test 
    initial begin  
        reset =1;
        wr_en = 0;
        rd_en = 0;
        din = 0;
        repeat (3) @(negedge clk);
        reset = 0;
                
      // Test 1: after reset, empty shouldbe 1 and full should be 0
      $display("Test 1: resetting");
      
      if (empty !== 1 || full !== 0) begin
        $display("[%0t] ERROR: Reset failed (empty=%b, full=%b)", $time, empty, full);
        error = error + 1;
      end
      
      //Test 2: write Depth words; full should go high right after the last one
      $display("Test 2: filling the array of depth (%0d)", Depth);
      for (i = 0; i < Depth; i = i + 1) begin
        write_word(8'hA0 + i[7:0]);
      end
      
      if (full !== 1'b1 || empty !== 1'b0) begin
        $display("[%0t] ERROR: Full flag did not raise after %0d writes", $time, Depth);
        error = error + 1;
      end
      
      
      repeat (2) @(posedge clk);
      if(error == 0)
        $display("PASS: No errors!!");
      else  
        $display("FAIL: Not all test passed, %0d errors", error);
      $finish;
      
      end 
      
    
endmodule
