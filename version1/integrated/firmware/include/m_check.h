/* m_check.h - RV32M instruction self-check.       Owner: Tadi Lakshmi Sai Srinivas */
#ifndef M_CHECK_H
#define M_CHECK_H

#include <stdint.h>

/* Returns 0 when all checks pass; bit n set = instruction n failed
 * (0 MUL, 1 MULH, 2 MULHSU, 3 MULHU, 4 DIV, 5 DIVU, 6 REM, 7 REMU). */
uint32_t rv32m_self_check(void);

#endif
