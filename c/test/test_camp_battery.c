/* Expected values come from the Python version in this repository. */
#include "camp_battery.h"

#include <math.h>
#include <stdio.h>

static int failed, passed;

static void check(int ok, int line)
{
    if (ok) {
        passed++;
    } else {
        failed++;
        printf("line %d failed\n", line);
    }
}

static void close_to(double got, double want, int line)
{
    check(fabs(got - want) <= 1e-9 * (1 + fabs(want)), line);
}

int main(void)
{
    const cb_load_t loads[] = {{45, 8, 1}, {5, 4, 2}, {10, 3, 2}};
    const cb_load_t bad_hours[] = {{45, 25, 1}};
    const cb_load_t bad_quantity[] = {{45, 8, 0}};

    close_to(cb_battery_wh(100, 12.8, 80), 1024.0, __LINE__);
    close_to(cb_battery_wh(70, 12, 50), 420.0, __LINE__);
    close_to(cb_used_wh(loads, 3, 100), 460.0, __LINE__);
    close_to(cb_used_wh(loads, 3, 85), 541.1764705882352, __LINE__);
    close_to(cb_days(1024, 460, 0), 2.226086956521739, __LINE__);
    close_to(cb_days(1024, 460, 200), 3.9384615384615387, __LINE__);
    check(cb_used_wh(NULL, 0, 100) == 0, __LINE__);
    check(isinf(cb_days(1024, 460, 460)), __LINE__);
    check(isinf(cb_days(1024, 460, 900)), __LINE__);
    check(isnan(cb_days(1024, 460, -1)), __LINE__);
    check(isnan(cb_battery_wh(0, 12, 80)), __LINE__);
    check(isnan(cb_battery_wh(100, 12, 0)), __LINE__);
    check(isnan(cb_battery_wh(100, 12, 101)), __LINE__);
    check(isnan(cb_battery_wh(100, 12, NAN)), __LINE__);
    check(isnan(cb_used_wh(NULL, 1, 100)), __LINE__);
    check(isnan(cb_used_wh(loads, 3, 0)), __LINE__);
    check(isnan(cb_used_wh(bad_hours, 1, 100)), __LINE__);
    check(isnan(cb_used_wh(bad_quantity, 1, 100)), __LINE__);

    printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
