module AXI_LITE_LED (
    input wire s_axi_clk,
    input wire s_axi_resetn,

//写输入
    input wire s_axi_AWADDR,
    input wire s_axi_AWVALID,
    input wire s_axi_WDATA,
    input wire s_axi_WSTRB,
    input wire s_axi_WVALID,
    input wire s_axi_BREADY,
//读输入
    input wire s_axi_ARADDR,
    input wire s_axi_ARVALID,
    input wire s_axi_RREADY,

//写输出
    output reg s_axi_AWREADY,
    output reg s_axi_WREADY,
    output reg s_axi_BVALID,
    output reg [1:0] s_axi_BRESP,

//读输出
    output reg s_axi_ARREADY,
    output reg s_axi_RVALID,
    output reg [31:0] s_axi_RDATA,
    output reg [1:0] s_axi_RRESP

//LED输出
    output reg [3:0] led;
);
    
endmodule