module AXI_DMA_Write( //reader data to someone address(ddr)
//system signal
    input wire              i_wire_clock,
    input wire              i_wire_resetn,

    input wire [31:0] 	    i_wire_address,
	input wire [31:0] 	    i_wire_length,

    input wire [31:0] 	    i_wire_data,
	input wire [3:0]		i_wire_data_valid,
	output wire[3:0]		o_wire_data_next,
	output wire 			o_wire_error,
	output wire 			o_wire_done,

//write address channel
    output wire             o_wire_M_AXI_AWID,
    output wire [31:0]      o_wire_M_AXI_AWADDR,
    output wire [7:0]       o_wire_M_AXI_AWLEN, //burst lentgh
    output wire [2:0]       o_wire_M_AXI_AWSIZE, //????
    output wire [1:0]       o_wire_M_AXI_AWBURST,
    output wire             o_wire_M_AXI_AWLOCK,
	output wire [3 : 0] 	o_wire_M_AXI_AWCACHE,
	output wire [2 : 0] 	o_wire_M_AXI_AWPROT,
	output wire [3 : 0] 	o_wire_M_AXI_AWQOS,
	output wire  			o_wire_M_AXI_AWVALID,
	input  wire 			i_wire_M_AXI_AWREADY,

//write data channel
    output wire [31 : 0] 	o_wire_M_AXI_WDATA,
    output wire [3 : 0] 	o_wire_M_AXI_WSTRB,
    output wire  			o_wire_M_AXI_WLAST,
    output wire 		 	o_wire_M_AXI_WVALID,
    input wire  			i_wire_M_AXI_WREADY,

//writer response channel
    input wire [0 : 0]		i_wire_M_AXI_BID,
    input wire [1 : 0] 		i_wire_M_AXI_BRESP,
    input wire  			i_wire_M_AXI_BVALID,
    output wire 			o_wire_M_AXI_BREADY
);




endmodule