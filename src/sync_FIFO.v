`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Jane Byun
// 
// Create Date: 12/09/2026 10:21:43 PM
// Design Name: 
// Module Name: sync_FIFO
// Project Name: sync_FIFO
// Target Devices: BASYS 3
// Tool Versions: 
// Description: Synchronous FIFO (First In First Out) memory array that reads 
// in the order it was written.
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module sync_FIFO #(
    parameter Depth=8, //number of words  
    Width =16)( //bits per word

    input wire clk,
    
    //active high synchronous reset 
    input wire reset, 

    //din carries the word being written
    input wire [Width-1:0] din,
    
    //wr_en requests a write
    input wire wr_en,
    
    //rd_en requests a read
    input wire rd_en,
    
    //flags
    //empty means there is no data to read
    output wire empty,
    
    //full means the buffer is full
    output wire full,
    
    //dout holds the word being read
    output reg [Width-1:0] dout
    );
    
    //number of bits needed to address depth slots
    localparam ADDR_WIDTH = $clog2(Depth);
    
    //Memory array
    reg [Width-1:0] fifo [0:Depth-1];

    //Pointers for full and empty

    //address counter that tracks which slot in the fifo memory array the next word will be written to/read from
    //extra "wrap" bit that tells whether the write pointer is a full lap ahead of the read pointer
    reg [ADDR_WIDTH:0] wptr;
    reg [ADDR_WIDTH:0] rptr;
    
    //which slots to write to / read from
    wire [ADDR_WIDTH-1:0] wr_addr = wptr[ADDR_WIDTH-1:0];
    wire [ADDR_WIDTH-1:0] rd_addr = rptr[ADDR_WIDTH-1:0];
    
    //array is empty when the pointers are at the same place and the same bit
    assign empty = (wptr == rptr);
    
    //array is full when the pointers are at the same place but the wrap bits are opposite
    assign full = (wr_addr == rd_addr) && (wptr[ADDR_WIDTH] != rptr[ADDR_WIDTH]);

    //**counter's upper values 9-15 will never be used, only ever go up to the 8 to check if the array is full**
	
	//writing
	always @ (posedge clk) begin
	   //in reset
	   if(reset) begin
	       //write pointer is set at 0 (to start at the beginning of the array)
	       wptr <= 0;	       
	   end else begin  
	       //write enable is true and array is not full
	       if (wr_en && !full) begin
	           //inside the array at the bit the pointer is at -> enter the word in din
	           fifo[wr_addr] <= din;
	           
	           //next words foes into the next slot
	           if (wr_addr == Depth - 1)
	               //Flipping the wrap bit because we were not full but were one lap ahead of read pointer
	               wptr <= {~wptr[ADDR_WIDTH], {ADDR_WIDTH{1'b0}}};
	           
	           //normal, wrap bit unchanged
	           else
	               wptr <= wptr + 1;
	           //incrementing the counter so that we don't write over the previous word
	       end
	   end
	 end
	 
	 //reading
	 //reading on the positive edge of the clock
	 always @ (posedge clk) begin
	   //if not in reset
	   if(reset) begin
	       //initializing
	       //setting the pointer to 0, start reading at the beginning of the array
	       rptr <= 0;
	       //making sure we aren't reading from a previous thing 
	       dout <= 0;
	       
	   end else begin
	   //read enable is true and the array is not empty (so there is something to read)
	       if(rd_en && !empty) begin
	           //Reading from where the address is inside the array
	           dout <= fifo[rd_addr];
	           
	           if(rd_addr == Depth-1)
	               rptr <= {~rptr[ADDR_WIDTH], {ADDR_WIDTH{1'b0}}};
	           else
	               rptr <= rptr + 1;
	           //incrementing the read pointer so that we are not reading the same thing over and over
	           
	       end
	   end
	 end
	       


endmodule
