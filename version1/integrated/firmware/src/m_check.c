/* ============================================================================
 * m_check.c - executes each RV32M instruction on corner cases and compares
 * with values from the RISC-V specification (M extension, version 2.0):
 *   - division by zero: quotient = all ones, remainder = dividend
 *   - signed overflow (-2^31 / -1): quotient = -2^31, remainder = 0
 * Inline assembly is used so that exactly these instructions run.
 * Owner: Tadi Lakshmi Sai Srinivas
 * Only built for RISC-V (not part of the native tests).
 * ========================================================================== */
#include "m_check.h"

#define RUN_OP(op, a, b, result) \
    __asm__ volatile (op " %0, %1, %2" : "=r"(result) : "r"(a), "r"(b))

typedef struct {
    uint32_t a;
    uint32_t b;
    uint32_t expected;
} m_case;

static uint32_t check_cases(int op, const m_case *cases, uint32_t count)
{
    uint32_t failed = 0;
    for (uint32_t i = 0; i < count; i++) {
        uint32_t a = cases[i].a;
        uint32_t b = cases[i].b;
        uint32_t r = 0;
        switch (op) {
            case 0: RUN_OP("mul",    a, b, r); break;
            case 1: RUN_OP("mulh",   a, b, r); break;
            case 2: RUN_OP("mulhsu", a, b, r); break;
            case 3: RUN_OP("mulhu",  a, b, r); break;
            case 4: RUN_OP("div",    a, b, r); break;
            case 5: RUN_OP("divu",   a, b, r); break;
            case 6: RUN_OP("rem",    a, b, r); break;
            default: RUN_OP("remu",  a, b, r); break;
        }
        if (r != cases[i].expected) {
            failed = 1u;
        }
    }
    return failed;
}

uint32_t rv32m_self_check(void)
{
    static const m_case mul_cases[] = {
        { 7u, 6u, 42u }, { 0xFFFFFFFFu, 0xFFFFFFFFu, 1u }, { 0x80000000u, 2u, 0u },
    };
    static const m_case mulh_cases[] = {
        { 0xFFFFFFFFu, 0xFFFFFFFFu, 0u },          /* (-1) x (-1) = 1 */
        { 0x80000000u, 0x80000000u, 0x40000000u },  /* 2^62 */
        { 0x80000000u, 0x7FFFFFFFu, 0xC0000000u },
    };
    static const m_case mulhsu_cases[] = {
        { 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFFu },  /* -1 x (2^32 - 1) */
        { 0x7FFFFFFFu, 0xFFFFFFFFu, 0x7FFFFFFEu },
    };
    static const m_case mulhu_cases[] = {
        { 0xFFFFFFFFu, 0xFFFFFFFFu, 0xFFFFFFFEu },
        { 0x80000000u, 0x00000002u, 0x00000001u },
    };
    static const m_case div_cases[] = {
        { (uint32_t)-20, 3u, (uint32_t)-6 },        /* rounds toward zero */
        { 20u, (uint32_t)-3, (uint32_t)-6 },
        { 0x80000000u, 0xFFFFFFFFu, 0x80000000u },  /* overflow */
        { 123u, 0u, 0xFFFFFFFFu },                  /* divide by zero */
    };
    static const m_case divu_cases[] = {
        { 0xFFFFFFFFu, 3u, 0x55555555u }, { 7u, 0u, 0xFFFFFFFFu },
    };
    static const m_case rem_cases[] = {
        { (uint32_t)-20, 3u, (uint32_t)-2 },        /* sign of the dividend */
        { 20u, (uint32_t)-3, 2u },
        { 0x80000000u, 0xFFFFFFFFu, 0u },           /* overflow */
        { (uint32_t)-9, 0u, (uint32_t)-9 },         /* divide by zero */
    };
    static const m_case remu_cases[] = {
        { 0xFFFFFFFFu, 3u, 0u }, { 7u, 0u, 7u },
    };

    uint32_t mask = 0;
    mask |= check_cases(0, mul_cases,    3u) << 0;
    mask |= check_cases(1, mulh_cases,   3u) << 1;
    mask |= check_cases(2, mulhsu_cases, 2u) << 2;
    mask |= check_cases(3, mulhu_cases,  2u) << 3;
    mask |= check_cases(4, div_cases,    4u) << 4;
    mask |= check_cases(5, divu_cases,   2u) << 5;
    mask |= check_cases(6, rem_cases,    4u) << 6;
    mask |= check_cases(7, remu_cases,   2u) << 7;
    return mask;
}
