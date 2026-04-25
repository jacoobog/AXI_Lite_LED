// 仿真时间单位/精度设置：
// 1ns 表示 `#1` 延时等于 1ns；
// 1ps 表示仿真器内部时间精度到 1ps。
`timescale 1ns / 1ps

// Testbench 顶层模块。
// 注意：testbench 本身不需要端口，因为它不是给外部硬件连接的，
// 它的作用是在仿真环境里“主动产生激励”，并检查 DUT 的输出。
module AXI_Lite_tb;

    // -------------------------------------------------------------------------
    // 1. 声明连接 DUT 的信号
    // -------------------------------------------------------------------------
    // 在 testbench 中：
    // - 由 testbench 主动驱动的信号声明为 reg，例如 clk、reset、VALID、READY 输入等；
    // - 由 DUT 输出、testbench 只观察的信号声明为 wire，例如 AWREADY、RDATA、led 等。

    // AXI-Lite 时钟和复位。
    // s_axi_aresetn 末尾的 n 表示 active low，也就是低电平复位。
    reg         s_axi_clk;
    reg         s_axi_aresetn;

    // AXI-Lite 写地址通道：
    // AWADDR  : 写地址
    // AWVALID : 主机告诉从机“写地址有效”
    // AWREADY : 从机告诉主机“我已经准备好接收写地址”
    reg  [31:0] s_axi_AWADDR;
    reg         s_axi_AWVALID;
    wire        s_axi_AWREADY;

    // AXI-Lite 写数据通道：
    // WDATA  : 写数据
    // WSTRB  : 字节写使能，每一位对应 WDATA 的 1 个 byte
    //          WSTRB[0] 对应 WDATA[7:0]
    //          WSTRB[1] 对应 WDATA[15:8]
    //          WSTRB[2] 对应 WDATA[23:16]
    //          WSTRB[3] 对应 WDATA[31:24]
    // WVALID : 主机告诉从机“写数据有效”
    // WREADY : 从机告诉主机“我已经准备好接收写数据”
    reg  [31:0] s_axi_WDATA;
    reg  [3:0]  s_axi_WSTRB;
    reg         s_axi_WVALID;
    wire        s_axi_WREADY;

    // AXI-Lite 写响应通道：
    // BVALID : 从机告诉主机“写响应有效”
    // BRESP  : 写响应状态，2'b00 一般表示 OKAY
    // BREADY : 主机告诉从机“我准备好接收写响应”
    wire        s_axi_BVALID;
    wire [1:0]  s_axi_BRESP;
    reg         s_axi_BREADY;

    // AXI-Lite 读地址通道：
    // ARADDR  : 读地址
    // ARVALID : 主机告诉从机“读地址有效”
    // ARREADY : 从机告诉主机“我已经准备好接收读地址”
    reg  [31:0] s_axi_ARADDR;
    reg         s_axi_ARVALID;
    wire        s_axi_ARREADY;

    // AXI-Lite 读数据通道：
    // RDATA  : 从机返回的读数据
    // RRESP  : 读响应状态，2'b00 一般表示 OKAY
    // RVALID : 从机告诉主机“读数据有效”
    // RREADY : 主机告诉从机“我准备好接收读数据”
    wire [31:0] s_axi_RDATA;
    wire [1:0]  s_axi_RRESP;
    wire        s_axi_RVALID;
    reg         s_axi_RREADY;

    // DUT 的 LED 输出。
    // 你的 RTL 里 led[3:0] 连接到了 reg0[3:0]。
    wire [3:0]  led;

    // 记录测试中发现的错误数量。
    // 每发现一个错误就 errors = errors + 1，最后根据它判断 TEST PASSED/FAILED。
    integer errors;

    // -------------------------------------------------------------------------
    // 2. 例化 DUT，也就是把被测模块放进 testbench
    // -------------------------------------------------------------------------
    // DUT = Design Under Test，被测设计。
    // 这里把 testbench 中声明的信号连接到 AXI_LITE_LED 模块的端口。
    AXI_LITE_LED dut (
        .s_axi_clk     (s_axi_clk),
        .s_axi_aresetn (s_axi_aresetn),

        .s_axi_AWADDR  (s_axi_AWADDR),
        .s_axi_AWVALID (s_axi_AWVALID),
        .s_axi_WDATA   (s_axi_WDATA),
        .s_axi_WSTRB   (s_axi_WSTRB),
        .s_axi_WVALID  (s_axi_WVALID),
        .s_axi_BREADY  (s_axi_BREADY),

        .s_axi_ARADDR  (s_axi_ARADDR),
        .s_axi_ARVALID (s_axi_ARVALID),
        .s_axi_RREADY  (s_axi_RREADY),

        .s_axi_AWREADY (s_axi_AWREADY),
        .s_axi_WREADY  (s_axi_WREADY),
        .s_axi_BVALID  (s_axi_BVALID),
        .s_axi_BRESP   (s_axi_BRESP),

        .s_axi_ARREADY (s_axi_ARREADY),
        .s_axi_RVALID  (s_axi_RVALID),
        .s_axi_RDATA   (s_axi_RDATA),
        .s_axi_RRESP   (s_axi_RRESP),

        .led           (led)
    );

    // -------------------------------------------------------------------------
    // 3. 产生时钟
    // -------------------------------------------------------------------------
    // 初始时钟为 0；
    // forever 表示永远循环；
    // 每隔 5ns 翻转一次，所以周期是 10ns，频率是 100MHz。
    initial begin
        s_axi_clk = 1'b0;
        forever #5 s_axi_clk = ~s_axi_clk;
    end

    // -------------------------------------------------------------------------
    // 4. 生成波形文件
    // -------------------------------------------------------------------------
    // 对支持 VCD 的仿真器，例如 Icarus Verilog，可以生成 AXI_Lite_tb.vcd。
    // 后续可以用 GTKWave 打开这个文件看信号波形。
    // Vivado xsim 也可以运行这些语句；同时 Vivado 自己也有波形窗口。
    initial begin
        $dumpfile("AXI_Lite_tb.vcd");
        $dumpvars(0, AXI_Lite_tb);
    end

    // -------------------------------------------------------------------------
    // 5. 初始化所有由 testbench 驱动的信号
    // -------------------------------------------------------------------------
    // task 可以理解成 Verilog 里的“过程/函数”，用来把重复操作封装起来。
    // init_signals 没有输入输出，只负责把所有输入信号放到一个已知状态。
    task init_signals;
        begin
            s_axi_aresetn = 1'b0;

            // 写地址通道空闲。
            s_axi_AWADDR  = 32'h0000_0000;
            s_axi_AWVALID = 1'b0;

            // 写数据通道空闲。
            s_axi_WDATA   = 32'h0000_0000;
            s_axi_WSTRB   = 4'b0000;
            s_axi_WVALID  = 1'b0;

            // 写响应通道空闲。
            s_axi_BREADY  = 1'b0;

            // 读地址通道空闲。
            s_axi_ARADDR  = 32'h0000_0000;
            s_axi_ARVALID = 1'b0;

            // 读数据通道空闲。
            s_axi_RREADY  = 1'b0;

            // 清零错误计数。
            errors        = 0;
        end
    endtask

    // -------------------------------------------------------------------------
    // 6. 复位流程
    // -------------------------------------------------------------------------
    // 你的模块复位信号是低有效，所以先拉低 s_axi_aresetn。
    // repeat (5) @(posedge s_axi_clk) 表示等待 5 个时钟上升沿。
    // 之后释放复位，再等待 2 个时钟，让电路进入稳定状态。
    task apply_reset;
        begin
            s_axi_aresetn = 1'b0;
            repeat (5) @(posedge s_axi_clk);
            s_axi_aresetn = 1'b1;
            repeat (2) @(posedge s_axi_clk);
        end
    endtask

    // -------------------------------------------------------------------------
    // 7. AXI-Lite 写操作任务
    // -------------------------------------------------------------------------
    // 使用方式：
    //   axi_write(地址, 数据, 字节写使能);
    //
    // AXI-Lite 写事务包含 3 个通道：
    //   1. 写地址通道 AW：AWADDR/AWVALID/AWREADY
    //   2. 写数据通道 W ：WDATA/WSTRB/WVALID/WREADY
    //   3. 写响应通道 B ：BRESP/BVALID/BREADY
    //
    // 一个通道握手成功的条件是：
    //   VALID == 1 且 READY == 1
    //
    // 这里为了适配你当前 RTL 的写法，AWVALID 和 WVALID 同时拉高。
    // 更完整的 AXI-Lite 从机通常也应该支持 AW 和 W 分开到达。
    task axi_write;
        input [31:0] addr;
        input [31:0] data;
        input [3:0]  strb;
        integer timeout;
        begin
            // 等到一个时钟上升沿后开始发起写事务。
            @(posedge s_axi_clk);

            // 给出写地址、写数据、写使能，并拉高 VALID。
            s_axi_AWADDR  <= addr;
            s_axi_AWVALID <= 1'b1;
            s_axi_WDATA   <= data;
            s_axi_WSTRB   <= strb;
            s_axi_WVALID  <= 1'b1;

            // 主机准备接收写响应。
            s_axi_BREADY  <= 1'b1;

            // 等待 AW 和 W 通道握手成功。
            // timeout 用来避免 DUT 有问题时仿真永远卡在 while 循环里。
            timeout = 0;
            while ((s_axi_AWREADY !== 1'b1 || s_axi_WREADY !== 1'b1) && timeout < 50) begin
                @(posedge s_axi_clk);
                timeout = timeout + 1;
            end

            if (timeout >= 50) begin
                $display("[%0t] ERROR: write address/data handshake timeout, addr=0x%08h", $time, addr);
                errors = errors + 1;
            end

            // 地址和数据握手完成后，主机撤销 AWVALID/WVALID。
            @(posedge s_axi_clk);
            s_axi_AWVALID <= 1'b0;
            s_axi_WVALID  <= 1'b0;
            s_axi_AWADDR  <= 32'h0000_0000;
            s_axi_WDATA   <= 32'h0000_0000;
            s_axi_WSTRB   <= 4'b0000;

            // 等待从机返回写响应 BVALID。
            timeout = 0;
            while (s_axi_BVALID !== 1'b1 && timeout < 50) begin
                @(posedge s_axi_clk);
                timeout = timeout + 1;
            end

            if (timeout >= 50) begin
                $display("[%0t] ERROR: write response timeout, addr=0x%08h", $time, addr);
                errors = errors + 1;
            end else if (s_axi_BRESP !== 2'b00) begin
                // BRESP 不是 2'b00，说明写响应不是 OKAY。
                $display("[%0t] ERROR: write response not OKAY, addr=0x%08h, BRESP=%b", $time, addr, s_axi_BRESP);
                errors = errors + 1;
            end

            // BVALID 和 BREADY 同时为 1 后，写响应通道握手完成。
            // 下一拍撤销 BREADY，让总线回到空闲。
            @(posedge s_axi_clk);
            s_axi_BREADY <= 1'b0;

            // 多等一拍，让 DUT 内部状态回到稳定空闲。
            @(posedge s_axi_clk);
        end
    endtask

    // -------------------------------------------------------------------------
    // 8. AXI-Lite 读操作任务
    // -------------------------------------------------------------------------
    // 使用方式：
    //   axi_read(地址, data);
    //
    // AXI-Lite 读事务包含 2 个通道：
    //   1. 读地址通道 AR：ARADDR/ARVALID/ARREADY
    //   2. 读数据通道 R ：RDATA/RRESP/RVALID/RREADY
    //
    // output [31:0] data 表示这个 task 会把读回来的数据带出去。
    task axi_read;
        input  [31:0] addr;
        output [31:0] data;
        integer timeout;
        begin
            // 等待时钟上升沿后发起读请求。
            @(posedge s_axi_clk);

            // 给出读地址，拉高 ARVALID；
            // 同时拉高 RREADY，表示主机准备接收读数据。
            s_axi_ARADDR  <= addr;
            s_axi_ARVALID <= 1'b1;
            s_axi_RREADY  <= 1'b1;

            // 等待读地址通道握手。
            timeout = 0;
            while (s_axi_ARREADY !== 1'b1 && timeout < 50) begin
                @(posedge s_axi_clk);
                timeout = timeout + 1;
            end

            if (timeout >= 50) begin
                $display("[%0t] ERROR: read address handshake timeout, addr=0x%08h", $time, addr);
                errors = errors + 1;
            end

            // 读地址握手完成后撤销 ARVALID。
            @(posedge s_axi_clk);
            s_axi_ARVALID <= 1'b0;
            s_axi_ARADDR  <= 32'h0000_0000;

            // 等待读数据有效。
            timeout = 0;
            while (s_axi_RVALID !== 1'b1 && timeout < 50) begin
                @(posedge s_axi_clk);
                timeout = timeout + 1;
            end

            if (timeout >= 50) begin
                $display("[%0t] ERROR: read data timeout, addr=0x%08h", $time, addr);
                errors = errors + 1;
                data = 32'hxxxx_xxxx;
            end else begin
                // RVALID 为 1 时采样 RDATA。
                data = s_axi_RDATA;

                // 检查读响应是否为 OKAY。
                if (s_axi_RRESP !== 2'b00) begin
                    $display("[%0t] ERROR: read response not OKAY, addr=0x%08h, RRESP=%b", $time, addr, s_axi_RRESP);
                    errors = errors + 1;
                end
            end

            // RVALID 和 RREADY 同时为 1 后，读数据通道握手完成。
            // 下一拍撤销 RREADY。
            @(posedge s_axi_clk);
            s_axi_RREADY <= 1'b0;

            // 多等一拍，让总线回到空闲。
            @(posedge s_axi_clk);
        end
    endtask

    // -------------------------------------------------------------------------
    // 9. 数据检查任务
    // -------------------------------------------------------------------------
    // check_data 用来比较实际值 actual 和期望值 expected。
    // name 是一段说明文字，用来在打印信息里说明当前检查的是哪一项。
    //
    // 这里使用 !== 而不是 !=：
    // - != 只比较 0/1；
    // - !== 还会把 X/Z 也纳入比较，更适合仿真检查。
    task check_data;
        input [255:0] name;
        input [31:0]  actual;
        input [31:0]  expected;
        begin
            if (actual !== expected) begin
                $display("[%0t] ERROR: %0s actual=0x%08h expected=0x%08h", $time, name, actual, expected);
                errors = errors + 1;
            end else begin
                $display("[%0t] PASS : %0s = 0x%08h", $time, name, actual);
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // 10. LED 检查任务
    // -------------------------------------------------------------------------
    // 因为你的模块最终目的是通过 AXI-Lite 控制 led，
    // 所以除了回读寄存器，也应该直接检查 led 输出是否正确。
    task check_led;
        input [3:0] expected;
        begin
            if (led !== expected) begin
                $display("[%0t] ERROR: led actual=%b expected=%b", $time, led, expected);
                errors = errors + 1;
            end else begin
                $display("[%0t] PASS : led = %b", $time, led);
            end
        end
    endtask

    // 用来接收 axi_read 读回来的数据。
    reg [31:0] read_data;

    // -------------------------------------------------------------------------
    // 11. 主测试流程
    // -------------------------------------------------------------------------
    // initial 块从仿真 0 时刻开始执行一次。
    // 这里把整个测试流程串起来：
    //   初始化 -> 复位 -> 读写寄存器 -> 检查 LED -> 打印测试结果 -> 结束仿真
    initial begin
        // 第一步：把所有输入信号设置到已知状态。
        init_signals;

        // 第二步：对 DUT 复位。
        apply_reset;

        // ---------------------------------------------------------------------
        // 测试 1：复位后 reg0 应该为 0，LED 也应该为 0000。
        // ---------------------------------------------------------------------
        axi_read(32'h0000_0000, read_data);
        check_data("reg0 reset value", read_data, 32'h0000_0000);
        check_led(4'b0000);

        // ---------------------------------------------------------------------
        // 测试 2：向 reg0 写入 0x0000000a。
        // 因为 led = reg0[3:0]，所以 LED 期望为 4'b1010。
        // 地址 0x00 对应 axi_awaddr[3:2] == 2'b00，也就是 reg0。
        // ---------------------------------------------------------------------
        axi_write(32'h0000_0000, 32'h0000_000a, 4'b1111);
        axi_read(32'h0000_0000, read_data);
        check_data("reg0 full write/read", read_data, 32'h0000_000a);
        check_led(4'b1010);

        // ---------------------------------------------------------------------
        // 测试 3：向 reg1 写入并回读。
        // 地址 0x04 对应地址位 [3:2] == 2'b01，也就是 reg1。
        // ---------------------------------------------------------------------
        axi_write(32'h0000_0004, 32'h1234_5678, 4'b1111);
        axi_read(32'h0000_0004, read_data);
        check_data("reg1 full write/read", read_data, 32'h1234_5678);

        // ---------------------------------------------------------------------
        // 测试 4：向 reg2 写入并回读。
        // 地址 0x08 对应地址位 [3:2] == 2'b10，也就是 reg2。
        // ---------------------------------------------------------------------
        axi_write(32'h0000_0008, 32'haaaa_5555, 4'b1111);
        axi_read(32'h0000_0008, read_data);
        check_data("reg2 full write/read", read_data, 32'haaaa_5555);

        // ---------------------------------------------------------------------
        // 测试 5：向 reg3 写入并回读。
        // 地址 0x0c 对应地址位 [3:2] == 2'b11，也就是 reg3。
        // ---------------------------------------------------------------------
        axi_write(32'h0000_000c, 32'hdead_beef, 4'b1111);
        axi_read(32'h0000_000c, read_data);
        check_data("reg3 full write/read", read_data, 32'hdead_beef);

        // ---------------------------------------------------------------------
        // 测试 6：测试 WSTRB 字节写使能。
        //
        // 当前 reg0 是 0x0000000a。
        // 写入数据是 0xffff_ff05，但 WSTRB = 4'b0001，
        // 表示只允许写最低 8 bit，也就是只更新 WDATA[7:0]。
        //
        // 所以 reg0 期望变成：
        //   原值高 24 bit：0x000000
        //   新值低  8 bit：0x05
        //   最终结果     ：0x00000005
        //
        // LED 连接 reg0[3:0]，所以 LED 期望为 4'b0101。
        // ---------------------------------------------------------------------
        axi_write(32'h0000_0000, 32'hffff_ff05, 4'b0001);
        axi_read(32'h0000_0000, read_data);
        check_data("reg0 byte strobe write", read_data, 32'h0000_0005);
        check_led(4'b0101);

        // ---------------------------------------------------------------------
        // 12. 汇总结果
        // ---------------------------------------------------------------------
        // 如果整个测试过程中 errors 一直是 0，说明所有检查都通过。
        // 否则打印失败和错误数量。
        if (errors == 0) begin
            $display("[%0t] TEST PASSED", $time);
        end else begin
            $display("[%0t] TEST FAILED, errors=%0d", $time, errors);
        end

        // 等待 20ns，让最后的波形更容易观察，然后结束仿真。
        #20;
        $finish;
    end

endmodule
