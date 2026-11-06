/* Separate demonstration firmware; production UART application is unchanged.
 * Independent volatile DMEM scratch work runs between short completion polls.
 * No access to IMG_IN or IMG_HW occurs while the accelerator owns them.
 * Scratch registers expose test results; this example does not implement UART.
 */
#include "platform.h"
#include "accel_driver.h"
static volatile uint32_t independent[64];
int main(void)
{
    filter_config config={G18_MODE_GAUSSIAN,0,128,{0}};
    accel_timing timing={0};
    uint32_t work=0;
    int status=accel_start(&config,2000000u);
    SCRATCH_WRITE(8,(uint32_t)status);
    if(status==ACCEL_OK) {
        do {
            for(uint32_t k=0;k<64;k++) independent[k]=work+k;
            work++;
            SCRATCH_WRITE(9,work);
            status=accel_poll();
        } while(status==ACCEL_IN_PROGRESS);
        /* In this demonstration, collect until safe even if a timeout/error
         * is observed. No hardware abort exists; a wedged device needs reset. */
        do { status=accel_collect(&timing); } while(status==ACCEL_IN_PROGRESS);
    }
    SCRATCH_WRITE(10,(uint32_t)status);
    SCRATCH_WRITE(11,timing.hardware_cycles);
    SCRATCH_WRITE(12,timing.path_cycles);
    SCRATCH_WRITE(13,timing.check_cycles);
    SCRATCH_WRITE(14,timing.poll_count);
    SCRATCH_WRITE(15,independent[63]);
    SCRATCH_WRITE(0,1);
    for(;;) { }
}
