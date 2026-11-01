/* startup.h - start-up self-check.                Owner: Tadi Lakshmi Sai Srinivas */
#ifndef STARTUP_H
#define STARTUP_H

#include "protocol.h"

/* Runs the five workloads on the stored image and the RV32M check. */
void run_startup_checks(startup_results *results, uint32_t (*m_check)(void));

#endif
