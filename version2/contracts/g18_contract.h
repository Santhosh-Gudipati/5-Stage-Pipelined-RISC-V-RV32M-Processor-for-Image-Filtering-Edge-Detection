/* ============================================================================
 * g18_contract.h  -  Group 18 shared constants, contract G18-IF v2.0
 * Do not edit alone: see G18_INTERFACE_CONTRACT.md and SHA256SUMS.
 * ========================================================================== */
#ifndef G18_CONTRACT_H
#define G18_CONTRACT_H

#define G18_CONTRACT_VERSION   0x00020000u   /* v2.0 */

/* Memory map */
#define G18_DMEM_BASE          0x00010000u
#define G18_IMG_IN_BASE        0x00020000u
#define G18_IMG_HW_BASE        0x00024000u
#define G18_IMG_SW_BASE        0x00028000u
#define G18_ACCEL_BASE         0x40000000u
#define G18_UART_BASE          0x40000100u
#define G18_COUNTER_BASE       0x40000200u
#define G18_SCRATCH_BASE       0x40000300u

/* Accelerator register offsets */
#define G18_ACC_CTRL           0x00u
#define G18_ACC_STATUS         0x04u
#define G18_ACC_MODE           0x08u
#define G18_ACC_SHIFT          0x0Cu
#define G18_ACC_THRESHOLD      0x10u
#define G18_ACC_CYCLES         0x14u
#define G18_ACC_WIDTH          0x18u
#define G18_ACC_HEIGHT         0x1Cu
#define G18_ACC_FORMAT         0x20u
#define G18_FORMAT_GRAY        0u
#define G18_FORMAT_RGB         1u

#define G18_ACC_COEFF0         0x40u

#define G18_CTRL_START         0x1u
#define G18_CTRL_CLEAR_DONE    0x2u
#define G18_CTRL_CLEAR_ERROR   0x4u
#define G18_STATUS_BUSY        0x1u
#define G18_STATUS_DONE        0x2u
#define G18_STATUS_ERROR       0x4u

/* Filter modes */
#define G18_MODE_GAUSSIAN      0u
#define G18_MODE_SHARPEN       1u
#define G18_MODE_SOBEL         2u
#define G18_MODE_CUSTOM        3u

/* Image */
#define G18_IMG_WIDTH          64u
#define G18_IMG_HEIGHT         64u
#define G18_IMG_PIXELS         4096u
#define G18_RGB_BYTES          12288u
#define G18_IMG_SIZE           12288u

#define G18_GAUSS_SHIFT        4u

/* UART */
#define G18_UART_TXDATA        0x0u
#define G18_UART_STATUS        0x4u
#define G18_UART_RXDATA        0x8u
#define G18_UART_CTRL          0xCu
#define G18_UART_TX_READY      0x1u
#define G18_UART_RX_AVAIL      0x2u
#define G18_UART_RX_OVERFLOW   0x4u
#define G18_UART_RX_FRAME_ERR  0x8u

/* Counters */
#define G18_CNT_CYCLE          0x0u
#define G18_CNT_INSTRET        0x4u
#define G18_CNT_STALL          0x8u

/* Protocol error codes */
#define G18_ERR_BAD_CONFIG     1u
#define G18_ERR_UNKNOWN_CMD    2u

#endif /* G18_CONTRACT_H */
