#include <stdio.h>

#include "camp_battery.h"

void app_main(void)
{
    const cb_load_t loads[] = {
        {45, 8, 1}, /* fridge: the compressor runs about 8 hours a day */
        {5, 4, 2},  /* two lamps */
    };
    double battery = cb_battery_wh(100, 12.8, 80);
    double used = cb_used_wh(loads, 2, 100);

    printf("Used per day: %.0f Wh\n", used);
    printf("Without sun the battery lasts %.1f days\n", cb_days(battery, used, 0));
}
