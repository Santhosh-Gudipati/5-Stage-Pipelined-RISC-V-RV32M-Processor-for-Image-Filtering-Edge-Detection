/* Driver lifecycle tests using controlled MMIO/time; no RTL-derived oracle. */
#include <stdio.h>
#include "platform.h"
#include "accel_driver.h"
#include "native_platform.h"
static unsigned checks, failures;
#define CHECK(c) do { checks++; if (!(c)) { failures++; printf("FAIL async driver line %d: %s\n",__LINE__,#c); } } while (0)
static filter_config good = {0,0,128,{0}};
static accel_timing timing;
static void complete(int result)
{
    mock.busy=0;mock.done=1;
    CHECK(accel_collect(&timing)==result);
    CHECK(!mock.done && !mock.error);
}
int main(void)
{
    mock_reset();
    CHECK(accel_poll()==ACCEL_ERR_STATE);
    CHECK(accel_collect(&timing)==ACCEL_ERR_STATE);
    CHECK(accel_start(0,100)==ACCEL_ERR_CONFIG);
    CHECK(accel_start(&good,0x80000000u)==ACCEL_ERR_CONFIG);
    filter_config bad=good;
    bad.mode=4;CHECK(accel_start(&bad,100)==ACCEL_ERR_CONFIG);
    bad=good;bad.shift=32;CHECK(accel_start(&bad,100)==ACCEL_ERR_CONFIG);
    bad=good;bad.threshold=65536;CHECK(accel_start(&bad,100)==ACCEL_ERR_CONFIG);
    CHECK(mock.reads==0 && mock.writes==0);
    mock.busy=1;mock.never_finish=1;
    CHECK(accel_start(&good,100)==ACCEL_ERR_BUSY);CHECK(mock.starts==0);
    mock_reset();mock.reject_configuration=1;
    CHECK(accel_start(&good,100)==ACCEL_ERR_CONFIG);CHECK(mock.starts==0);
    mock_reset();mock.done=1;mock.error=1;mock.never_finish=1;mock.reported_cycles=65802;
    CHECK(accel_start(&good,1000)==ACCEL_OK);
    CHECK(mock.busy && !mock.done && !mock.error && mock.starts==1);
    CHECK(mock.status_reads==2 && mock.status_polls==0); /* start does not wait */
    uint32_t reads=mock.status_reads,writes=mock.writes;
    CHECK(accel_start(&good,1000)==ACCEL_ERR_BUSY);
    CHECK(accel_configure(&good)==ACCEL_ERR_BUSY);
    CHECK(mock.status_reads==reads && mock.writes==writes);
    CHECK(accel_poll()==ACCEL_IN_PROGRESS);CHECK(mock.status_reads==reads+1);
    CHECK(accel_collect(0)==ACCEL_ERR_CONFIG);
    CHECK(accel_collect(&timing)==ACCEL_IN_PROGRESS);
    volatile uint32_t independent=0;
    for(uint32_t n=0;n<32;n++) independent+=n;
    CHECK(independent==496 && mock.busy); /* native work; RTL test proves real overlap */
    complete(ACCEL_OK);
    CHECK(timing.hardware_cycles==65802 && timing.path_cycles>0);
    CHECK(timing.poll_count==3 && timing.check_cycles==21 && timing.wait_cycles==0);
    CHECK(accel_collect(&timing)==ACCEL_ERR_STATE);
    CHECK(accel_poll()==ACCEL_ERR_STATE);
    /* Multiple operations and sticky flags are consumed only by collect. */
    for(unsigned n=0;n<4;n++) {
        CHECK(accel_start(&good,1000)==ACCEL_OK);
        mock.busy=0;mock.done=1;CHECK(accel_poll()==ACCEL_OK);
        CHECK(accel_start(&good,1000)==ACCEL_ERR_BUSY);
        complete(ACCEL_OK);CHECK(timing.poll_count==1);
    }
    /* Unsigned elapsed subtraction across 32-bit rollover; deadline in cycles. */
    mock_reset();mock.never_finish=1;mock.cycle_counter=0xfffffff0u;
    CHECK(accel_start(&good,40)==ACCEL_OK);
    CHECK(accel_poll()==ACCEL_IN_PROGRESS);CHECK(mock.cycle_counter<16);
    mock.cycle_counter+=30;
    CHECK(accel_poll()==ACCEL_ERR_TIMEOUT);CHECK(mock.busy);
    CHECK(accel_start(&good,40)==ACCEL_ERR_BUSY);
    CHECK(accel_collect(&timing)==ACCEL_IN_PROGRESS);
    complete(ACCEL_ERR_TIMEOUT);CHECK(timing.path_cycles>=40);
    CHECK(accel_start(&good,1000)==ACCEL_OK);complete(ACCEL_OK);
    /* Completion sampled on/after deadline wins if no prior timeout latched. */
    mock_reset();CHECK(accel_start(&good,1)==ACCEL_OK);complete(ACCEL_OK);
    /* Zero budget disables timeout, irrespective of elapsed time/poll count. */
    mock_reset();mock.never_finish=1;CHECK(accel_start(&good,0)==ACCEL_OK);
    mock.cycle_counter+=1000000;CHECK(accel_poll()==ACCEL_IN_PROGRESS);complete(ACCEL_OK);
    /* Error while busy cannot release ownership; collection waits for idle. */
    mock_reset();mock.never_finish=1;CHECK(accel_start(&good,1000)==ACCEL_OK);
    mock.error=1;CHECK(accel_poll()==ACCEL_ERR_CONFIG);
    CHECK(accel_collect(&timing)==ACCEL_IN_PROGRESS);
    CHECK(accel_start(&good,1000)==ACCEL_ERR_BUSY);complete(ACCEL_ERR_CONFIG);
    /* Hardware reset/lost completion is reported, never mistaken for DONE. */
    mock_reset();CHECK(accel_start(&good,1000)==ACCEL_OK);mock.busy=0;mock.done=0;
    CHECK(accel_poll()==ACCEL_ERR_STATE);CHECK(accel_collect(&timing)==ACCEL_ERR_STATE);
    /* Original blocking entry point uses the new lifecycle and releases on success. */
    mock_reset();mock.reported_cycles=65802;
    CHECK(accel_run(&good,1000,&timing)==ACCEL_OK);
    CHECK(timing.wait_cycles>0 && timing.check_cycles>0 && timing.poll_count>0);
    CHECK(timing.hardware_cycles==65802);
    CHECK(accel_run(&good,1000,0)==ACCEL_ERR_CONFIG);
    mock_reset();mock.never_finish=1;
    CHECK(accel_run(&good,50,&timing)==ACCEL_ERR_TIMEOUT);
    CHECK(mock.busy && mock.status_polls<10); /* elapsed deadline, not 50 polls */
    CHECK(accel_run(&good,1000,&timing)==ACCEL_ERR_BUSY);complete(ACCEL_ERR_TIMEOUT);
    CHECK(accel_start(&good,1000)==ACCEL_OK);complete(ACCEL_OK);
    printf("COVER async driver checks=%u failures=%u: prompt start/poll, ownership, wrap, timeout recovery, errors, repeated runs, blocking API\n",checks,failures);
    return failures?1:0;
}
