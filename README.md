# AXI Lite LED

这是一个基于 Zynq 的 AXI-Lite LED 控制实验工程。PL 端实现了一个 AXI-Lite 从设备 `AXI_LITE_LED`，PS 端通过 Vitis 程序访问该外设寄存器，从而控制 LED 输出。

## 工程内容

```text
.
├── RTL/
│   └── AXI_Lite.v              # AXI-Lite LED 外设 RTL
├── TB/
│   └── AXI_Lite_tb.v           # RTL 仿真 testbench
├── AXI_Lite_LED/               # Vivado 工程目录，主要是工程/生成文件
├── AXI_Lite_LED_Vitis/         # Vitis 工程目录，主要是工程/生成文件
│   └── app_component/src/
│       └── main.c              # PS 端测试程序
└── .gitignore                  # 只跟踪手写源码，忽略工程生成物
```

## RTL 设计

`RTL/AXI_Lite.v` 中的 `AXI_LITE_LED` 模块实现了一个简单的 AXI-Lite 从设备，内部包含 4 个 32 位寄存器：

| Offset | Register | 用途 |
| --- | --- | --- |
| `0x00` | `reg0` | LED 控制寄存器 |
| `0x04` | `reg1` | 通用读写寄存器 |
| `0x08` | `reg2` | 通用读写寄存器 |
| `0x0c` | `reg3` | 通用读写寄存器 |

LED 连接关系：

```verilog
led[0] = reg0[0];
led[1] = reg0[1];
led[2] = reg0[2];
led[3] = reg0[3];
```

因此，PS 端向 `reg0` 写入不同的低 4 位数值，就可以控制 4 个 LED 的亮灭。

## PS 端程序

`AXI_Lite_LED_Vitis/app_component/src/main.c` 使用 Vitis 自动生成的 `xparameters.h` 获取外设基地址：

```c
#define AXI_LITE_LED_BASEADDR XPAR_AXI_LITE_LED_0_BASEADDR
```

程序通过 `Xil_Out32()` 向 AXI-Lite 外设的 `reg0` 写数据，并周期性翻转 `LED1_MASK` 对应的 LED 位。

## 仿真

`TB/AXI_Lite_tb.v` 对 AXI-Lite 读写通道进行了基础验证，包括：

- 复位后寄存器初值检查
- `reg0` 至 `reg3` 的读写检查
- `WSTRB` 字节写使能检查
- `led[3:0]` 输出检查

仿真通过时会打印 `TEST PASSED`。

## Git 管理策略

Vivado 和 Vitis 会生成大量中间文件、工程缓存和编译产物。当前仓库的 `.gitignore` 采用白名单方式，默认忽略所有文件，只跟踪手写源码和文档：

- `RTL/**/*.v`
- `TB/**/*.v`
- `AXI_Lite_LED_Vitis/app_component/src/**/*.c`
- `README.md`
- `.gitignore`

如果后续需要把约束文件、Tcl 脚本或其它手写文件纳入版本管理，可以在 `.gitignore` 中继续添加对应的放行规则。
