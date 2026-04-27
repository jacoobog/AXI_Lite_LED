#include "sleep.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xil_types.h"
#include "xparameters.h"

/*
 * PL 端 AXI_LITE_LED_0 IP 的基地址。
 * 该宏来自 Vitis 平台自动生成的 xparameters.h：
 *
 *   #define XPAR_AXI_LITE_LED_0_BASEADDR 0x40000000
 *
 * PS 访问这个地址时，会通过 Zynq 的 AXI GP 主接口访问 PL 里的 AXI-Lite 从机。
 */
#define AXI_LITE_LED_BASEADDR  XPAR_AXI_LITE_LED_0_BASEADDR

/*
 * 你的 RTL 中一共有 4 个寄存器：
 *
 *   reg0: offset 0x00
 *   reg1: offset 0x04
 *   reg2: offset 0x08
 *   reg3: offset 0x0c
 *
 * LED 输出连接关系在 RTL 末尾：
 *
 *   led[0] = reg0[0]
 *   led[1] = reg0[1]
 *   led[2] = reg0[2]
 *   led[3] = reg0[3]
 *
 * 所以要控制 PL 端第 1 个 LED，这里写 reg0 的 bit0。
 * 如果你的板卡原理图/约束文件把 LED1 命名为 led[1]，把 LED1_MASK 改成 0x00000002U。
 */
#define LED_REG0_OFFSET        0x00U
#define LED1_MASK              0x00000004U

int main(void)
{
    u32 led_value = 0U;

    xil_printf("AXI Lite LED test start\r\n");
    xil_printf("AXI_LITE_LED_0 base address: 0x%08x\r\n",
               (unsigned int)AXI_LITE_LED_BASEADDR);

    /*
     * 先把 reg0 清零，确保所有 LED 初始为灭。
     * Xil_Out32(addr, data) 的作用是向 32 位地址写入 32 位数据。
     */
    Xil_Out32(AXI_LITE_LED_BASEADDR + LED_REG0_OFFSET, led_value);

    while (1) {
        /*
         * 翻转 LED1 对应的 bit。
         *
         * 第一次循环：
         *   led_value = 0x0 ^ 0x1 = 0x1，LED1 亮
         *
         * 第二次循环：
         *   led_value = 0x1 ^ 0x1 = 0x0，LED1 灭
         *
         * 之后一直重复，因此 LED1 每 1 秒翻转一次。
         */
        led_value ^= LED1_MASK;

        /*
         * 写 PL 端 AXI-Lite 寄存器 reg0。
         * RTL 中 reg0[0] 会直接驱动 led[0]。
         */
        Xil_Out32(AXI_LITE_LED_BASEADDR + LED_REG0_OFFSET, led_value);

        /*
         * 裸机 BSP 提供的秒级延时函数。
         * sleep(1) 表示延时约 1 秒。
         */
        sleep(1);
    }

    return 0;
}
