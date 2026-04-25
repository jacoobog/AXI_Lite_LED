module AXI_LITE_LED (
    input wire s_axi_clk,
    input wire s_axi_aresetn, //asynchronously reset, active low, Asynchronous reset, synchronous release

//write input
    input wire [31:0] s_axi_AWADDR, //write address
    input wire s_axi_AWVALID,//write address valid
    input wire [31:0] s_axi_WDATA,//write data
    input wire [3:0] s_axi_WSTRB, //Write strobes,There is one writestrobe bit for each eight bits of the write data bus. 
    input wire s_axi_WVALID,//write data valid
    input wire s_axi_BREADY,//write response ready

//read input
    input wire s_axi_ARADDR,//read address
    input wire s_axi_ARVALID,//read address valid
    input wire s_axi_RREADY, //read response ready

//write output
    output reg s_axi_AWREADY,//write address ready
    output reg s_axi_WREADY,//write data ready
    output reg s_axi_BVALID,//write response valids
    output reg [1:0] s_axi_BRESP,//write response (three types)

//read output
    output reg s_axi_ARREADY,//read address ready
    output reg s_axi_RVALID,//read response valid
    output reg [31:0] s_axi_RDATA,//read response data
    output reg [1:0] s_axi_RRESP//read response (three types)

//LED output
    output reg [3:0] led;
);
    
//3 regusters
    reg [31:0]	slv_reg0;
	reg [31:0]	slv_reg1;
	reg [31:0]	slv_reg2;
	reg [31:0]	slv_reg3;

//internal signals
    reg [31:0] axi_awaddr;
    reg axi_awready;
    reg s_axi_bvalid;
    reg s_axi_wready;

    reg aw_en;


//connect internal signals
    assign axi_awready = s_axi_AWREADY;
    assign s_axi_bvalid = s_axi_BVALID;
    assign s_axi_wready = s_axi_WREADY;



//write address channel
    always @(posedge s_axi_clk) //write address ready signal
    begin 
        if(!s_axi_aresetn)
            begin
                axi_awready <= 0;
                aw_en <= 1'b1;
            end
        else
            begin
                if(~axi_awready && s_axi_AWVALID && s_axi_WVALID && aw_en)
                    begin
                        axi_awready <= 1'b1;
                        aw_en <= 1'b0;
                    end
                else if(s_axi_BVALID && s_axi_BREADY)
                    begin
                        axi_awready <= 1'b0;
                        aw_en <= 1'b1;
                    end
                else
                     axi_awready <= 1'b0;
            end
        
    end

    always @(posedge s_axi_clk) //write address into 
    begin
        if(!s_axi_aresetn)
            begin
                axi_awaddr <= 0;
            end
        else if(~axi_awready && s_axi_AWVALID && s_axi_WVALID && aw_en)
            begin
                axi_awaddr <= s_axi_AWADDR;
            end
        else
            axi_awaddr <= 0;
    end

    always @(posedge s_axi_clk) //write data ready signal
    begin
        if(!s_axi_aresetn)
            begin
                s_axi_wready <= 0;
            end
        else if(~s_axi_wready && s_axi_AWVALID && s_axi_WVALID && aw_en)
            begin
                s_axi_wready <= 1'b1;
            end
        else
            s_axi_wready <= 0;
    end






endmodule