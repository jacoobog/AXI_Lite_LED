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
    input wire [31:0] s_axi_ARADDR,//read address
    input wire s_axi_ARVALID,//read address valid
    input wire s_axi_RREADY, //read response ready

//write output
    output wire s_axi_AWREADY,//write address ready
    output wire s_axi_WREADY,//write data ready
    output wire s_axi_BVALID,//write response valids
    output wire [1:0] s_axi_BRESP,//write response (three types)

//read output
    output wire s_axi_ARREADY,//read address ready
    output wire s_axi_RVALID,//read response valid
    output wire [31:0] s_axi_RDATA,//read response data
    output wire [1:0] s_axi_RRESP,//read response (three types)   

//LED output
    output wire [3:0] led
);
    
    integer	 byte_index;


//4 registers
    reg [31:0]	reg0;
	reg [31:0]	reg1;
	reg [31:0]	reg2;
	reg [31:0]	reg3;

//internal signals
    reg [31:0] axi_awaddr;
    reg axi_awready;
    reg s_axi_bvalid;
    reg s_axi_wready;
    reg [1:0] s_axi_bresp;
    reg s_axi_arready;
    reg [31:0] s_axi_araddr;
    reg s_axi_rvalid;
    reg [1:0] s_axi_rresp;
    reg [31:0] s_axi_rdata;

    reg aw_en;
    wire reg_wren;
    wire reg_rden;
    reg [31:0] reg_data_out;



//connect internal signals
    assign s_axi_AWREADY = axi_awready;
    assign s_axi_BVALID = s_axi_bvalid;
    assign s_axi_WREADY = s_axi_wready;
    assign s_axi_BRESP = s_axi_bresp;
    assign s_axi_ARREADY = s_axi_arready;
    assign s_axi_RVALID = s_axi_rvalid;
    assign s_axi_RRESP = s_axi_rresp;
    assign s_axi_RDATA = s_axi_rdata;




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

    assign reg_wren = (axi_awready && s_axi_wready && s_axi_AWVALID && s_axi_WVALID); //enable to writing data to register


    always @(posedge s_axi_clk) //write data to register
    begin
        if(!s_axi_aresetn)
            begin
                reg0 <= 0;
                reg1 <= 0;
                reg2 <= 0;
                reg3 <= 0;
            end
        else
            begin
                if(reg_wren)
                    begin
                        case(axi_awaddr[3:2])
                            2'b00:
                                for(byte_index = 0; byte_index <= 4 - 1; byte_index = byte_index + 1)
                                    if(s_axi_WSTRB[byte_index] == 1)
                                        begin
                                            reg0[(byte_index*8) +: 8] <= s_axi_WDATA[(byte_index*8) +: 8]; //reg0[byte_index*8 + 7 : byte_index*8]
                                        end
                            2'b01:
                                for(byte_index = 0; byte_index <= 4 - 1; byte_index = byte_index + 1)
                                    if(s_axi_WSTRB[byte_index] == 1)
                                        begin
                                            reg1[(byte_index*8) +: 8] <= s_axi_WDATA[(byte_index*8) +: 8]; //reg1[byte_index*8 + 7 : byte_index*8]
                                        end
                            2'b10:
                                for(byte_index = 0; byte_index <= 4 - 1; byte_index = byte_index + 1)
                                    if(s_axi_WSTRB[byte_index] == 1)
                                        begin
                                            reg2[(byte_index*8) +: 8] <= s_axi_WDATA[(byte_index*8) +: 8]; //reg2[byte_index*8 + 7 : byte_index*8]
                                        end
                            2'b11:
                                for(byte_index = 0; byte_index <= 4 - 1; byte_index = byte_index + 1)
                                    if(s_axi_WSTRB[byte_index] == 1)
                                        begin
                                            reg3[(byte_index*8) +: 8] <= s_axi_WDATA[(byte_index*8) +: 8]; //reg3[byte_index*8 + 7 : byte_index*8]
                                        end
                            default: 
                                begin
                                    reg0 <= reg0;
                                    reg1 <= reg1;
                                    reg2 <= reg2;
                                    reg3 <= reg3;
                                end
                        endcase
                    end
            end
    end



    always @(posedge s_axi_clk) //write response signal
    begin
        if(!s_axi_aresetn)
            begin
                s_axi_bvalid <= 0;
                s_axi_bresp <= 2'b0;
            end
        else
            begin
                if(~s_axi_bvalid && axi_awready && s_axi_AWVALID && s_axi_wready && s_axi_WVALID)
                    begin
                        s_axi_bvalid <= 1;
                        s_axi_bresp <= 2'b0;
                    end
                else
                    begin
                        if(s_axi_bvalid && s_axi_BREADY) //handshake end
                            begin
                                s_axi_bvalid <= 0;
                            end
                    end
            end

    end



    always @(posedge s_axi_clk) //read address ready signel
    begin
        if(!s_axi_aresetn)
            begin
                s_axi_arready <= 0;
                s_axi_araddr <= 0;
            end
        else
            begin
                if(~s_axi_arready && s_axi_ARVALID)
                    begin
                        s_axi_arready <= 1;
                        s_axi_araddr <= s_axi_ARADDR;
                    end
                else 
                    begin
                        s_axi_arready <= 0;
                    end
            end

    end

    always @(posedge s_axi_clk) //read data/response signel
    begin
        if(!s_axi_aresetn)
            begin
                s_axi_rvalid <= 0;
                s_axi_rresp <= 2'b0;
            end
        else
            begin
                if(s_axi_arready && s_axi_ARVALID && ~s_axi_rvalid)
                    begin
                        s_axi_rvalid <= 1;
                        s_axi_rresp <= 2'b0;
                    end
                else if(s_axi_rvalid && s_axi_RREADY)
                    begin
                        s_axi_rvalid <= 0;
                    end
            end
    end


    assign reg_rden = s_axi_arready && s_axi_ARVALID && ~s_axi_rvalid; //enable to writing data to PS

    always @(*) //latch data from register
    begin
        case (s_axi_araddr[3:2])
            2'b00:
                begin
                    reg_data_out <= reg0;
                end
            2'b01:
                begin
                    reg_data_out <= reg1;
                end
            2'b10:
                begin
                    reg_data_out <= reg2;
                end
            2'b11:
                begin
                    reg_data_out <= reg3;
                end
            default:
                begin
                    reg_data_out <= reg_data_out;
                end
        endcase
    end

    always @(posedge s_axi_clk) //transfer the reg_data_out in the register to the rdata
        begin
            if(!s_axi_aresetn)
                begin
                    s_axi_rdata <= 0;
                end
            else 
                begin
                    if(reg_rden)
                        begin
                            s_axi_rdata <= reg_data_out;
                        end
                end

        end


    assign led[0] = reg0[0];
    assign led[1] = reg0[1];
    assign led[2] = reg0[2];
    assign led[3] = reg0[3];



endmodule