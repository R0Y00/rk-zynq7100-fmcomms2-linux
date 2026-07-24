#include "sleep.h"
#include "xgpiops.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "xspips.h"

#define AD9361_GPIO_RESET       100U
#define AD9361_PRODUCT_ID_REG   0x037U
#define AD9361_PRODUCT_ID_MASK  0xF8U
#define AD9361_PRODUCT_ID_VALUE 0x08U

#define ADI_REG_VERSION         0x0000U
#define ADI_REG_ID              0x0004U
#define ADI_REG_SCRATCH         0x0008U
#define SCRATCH_TEST_VALUE      0xA5A55A5AU

static XGpioPs gpio;
static XSpiPs spi;

static int check_axi_core(void)
{
    const UINTPTR base = (UINTPTR)XPAR_AXI_AD9361_0_BASEADDR;
    const u32 version = Xil_In32(base + ADI_REG_VERSION);
    const u32 id = Xil_In32(base + ADI_REG_ID);
    const u32 saved = Xil_In32(base + ADI_REG_SCRATCH);
    u32 readback;

    Xil_Out32(base + ADI_REG_SCRATCH, SCRATCH_TEST_VALUE);
    readback = Xil_In32(base + ADI_REG_SCRATCH);
    Xil_Out32(base + ADI_REG_SCRATCH, saved);

    xil_printf("[PL] AD9361 core version=0x%08x id=0x%08x\r\n",
               (unsigned int)version, (unsigned int)id);
    xil_printf("[PL] scratch write/read: 0x%08x -> 0x%08x\r\n",
               (unsigned int)SCRATCH_TEST_VALUE, (unsigned int)readback);

    if ((version == 0U) || (version == 0xFFFFFFFFU) ||
        (readback != SCRATCH_TEST_VALUE)) {
        xil_printf("[FAIL] AXI AD9361 core access\r\n");
        return XST_FAILURE;
    }

    xil_printf("[PASS] AXI AD9361 core access\r\n");
    return XST_SUCCESS;
}

static int check_dmac(const char *name, UINTPTR base)
{
    const u32 version = Xil_In32(base + ADI_REG_VERSION);

    xil_printf("[PL] %s version=0x%08x\r\n", name,
               (unsigned int)version);
    if ((version == 0U) || (version == 0xFFFFFFFFU)) {
        xil_printf("[FAIL] %s access\r\n", name);
        return XST_FAILURE;
    }

    xil_printf("[PASS] %s access\r\n", name);
    return XST_SUCCESS;
}

static int reset_ad9361(void)
{
    XGpioPs_Config *config;
    int status;

    config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    if (config == NULL) {
        xil_printf("[FAIL] GPIO configuration lookup\r\n");
        return XST_FAILURE;
    }

    status = XGpioPs_CfgInitialize(&gpio, config, config->BaseAddr);
    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] GPIO initialization: %d\r\n", status);
        return status;
    }

    XGpioPs_SetDirectionPin(&gpio, AD9361_GPIO_RESET, 1U);
    XGpioPs_SetOutputEnablePin(&gpio, AD9361_GPIO_RESET, 1U);
    XGpioPs_WritePin(&gpio, AD9361_GPIO_RESET, 0U);
    usleep(10000U);
    XGpioPs_WritePin(&gpio, AD9361_GPIO_RESET, 1U);
    usleep(20000U);

    xil_printf("[PASS] AD9361 reset GPIO %u toggled low -> high\r\n",
               (unsigned int)AD9361_GPIO_RESET);
    return XST_SUCCESS;
}

static int init_spi(void)
{
    XSpiPs_Config *config;
    int status;

    config = XSpiPs_LookupConfig(XPAR_XSPIPS_0_BASEADDR);
    if (config == NULL) {
        xil_printf("[FAIL] SPI0 configuration lookup\r\n");
        return XST_FAILURE;
    }

    status = XSpiPs_CfgInitialize(&spi, config, config->BaseAddress);
    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] SPI0 initialization: %d\r\n", status);
        return status;
    }

    status = XSpiPs_SetOptions(&spi, XSPIPS_MASTER_OPTION |
                               XSPIPS_FORCE_SSELECT_OPTION |
                               XSPIPS_CLK_PHASE_1_OPTION);
    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] SPI0 option setup: %d\r\n", status);
        return status;
    }

    status = XSpiPs_SetClkPrescaler(&spi, XSPIPS_CLK_PRESCALE_64);
    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] SPI0 clock setup: %d\r\n", status);
        return status;
    }

    status = XSpiPs_SetSlaveSelect(&spi, 0U);
    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] SPI0 slave-select setup: %d\r\n", status);
        return status;
    }

    xil_printf("[PASS] PS SPI0 initialized (mode 1, CS0)\r\n");
    return XST_SUCCESS;
}

static int ad9361_read_reg(u16 reg, u8 *value)
{
    u8 tx[3];
    u8 rx[3] = {0U, 0U, 0U};
    int status;

    /* AD9361 command bit 15: 0 = read, 1 = write. */
    tx[0] = (u8)((reg >> 8U) & 0x03U);
    tx[1] = (u8)(reg & 0xFFU);
    tx[2] = 0U;

    status = XSpiPs_PolledTransfer(&spi, tx, rx, sizeof(tx));
    if (status == XST_SUCCESS)
        *value = rx[2];

    return status;
}

static int check_ad9361_product_id(void)
{
    u8 product_id = 0U;
    int status = ad9361_read_reg(AD9361_PRODUCT_ID_REG, &product_id);

    if (status != XST_SUCCESS) {
        xil_printf("[FAIL] AD9361 SPI transfer: %d\r\n", status);
        return status;
    }

    xil_printf("[RF] AD9361 register 0x037 = 0x%02x\r\n", product_id);
    if ((product_id & AD9361_PRODUCT_ID_MASK) != AD9361_PRODUCT_ID_VALUE) {
        xil_printf("[FAIL] AD9361 product ID mismatch\r\n");
        return XST_FAILURE;
    }

    xil_printf("[PASS] AD9361 SPI product ID\r\n");
    return XST_SUCCESS;
}

int main(void)
{
    unsigned int failures = 0U;

    xil_printf("\r\n========================================\r\n");
    xil_printf(" RK-ZYNQ7100 + FMCOMMS2 bare-metal self-test\r\n");
    xil_printf("========================================\r\n");
    xil_printf("AD9361 AXI : 0x%08x\r\n",
               (unsigned int)XPAR_AXI_AD9361_0_BASEADDR);
    xil_printf("RX DMAC     : 0x%08x\r\n",
               (unsigned int)XPAR_AXI_DMAC_0_BASEADDR);
    xil_printf("TX DMAC     : 0x%08x\r\n",
               (unsigned int)XPAR_AXI_DMAC_1_BASEADDR);

    if (check_axi_core() != XST_SUCCESS)
        failures++;
    if (check_dmac("RX DMAC", XPAR_AXI_DMAC_0_BASEADDR) != XST_SUCCESS)
        failures++;
    if (check_dmac("TX DMAC", XPAR_AXI_DMAC_1_BASEADDR) != XST_SUCCESS)
        failures++;
    if (reset_ad9361() != XST_SUCCESS)
        failures++;
    if (init_spi() != XST_SUCCESS) {
        failures++;
    } else if (check_ad9361_product_id() != XST_SUCCESS) {
        failures++;
    }

    if (failures == 0U) {
        xil_printf("\r\nSELF-TEST PASS\r\n");
    } else {
        xil_printf("\r\nSELF-TEST FAIL: %u stage(s) failed\r\n", failures);
    }

    while (1) {
        usleep(1000000U);
    }
}
