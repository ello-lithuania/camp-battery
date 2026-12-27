/* SPDX-License-Identifier: MIT */
#include "camp_battery.h"

#include <math.h>

double cb_battery_wh(double amp_hours, double volts, double usable)
{
    if (!isfinite(amp_hours) || amp_hours <= 0 || !isfinite(volts) || volts <= 0) {
        return NAN;
    }
    if (!(usable > 0 && usable <= 100)) {
        return NAN;
    }
    return amp_hours * volts * usable / 100;
}

double cb_used_wh(const cb_load_t *loads, size_t count, double efficiency)
{
    double used = 0;
    size_t i;

    if ((loads == NULL && count > 0) || !(efficiency > 0 && efficiency <= 100)) {
        return NAN;
    }
    for (i = 0; i < count; i++) {
        const cb_load_t *l = &loads[i];

        if (!isfinite(l->watts) || l->watts < 0 || !(l->hours >= 0 && l->hours <= 24) || l->quantity < 1) {
            return NAN;
        }
        used += l->watts * l->hours * l->quantity * 100 / efficiency;
    }
    return used;
}

double cb_days(double battery_wh, double used_wh, double solar_wh)
{
    double net = used_wh - solar_wh;

    if (!isfinite(battery_wh) || battery_wh < 0 || !isfinite(used_wh) || used_wh < 0 || !isfinite(solar_wh) || solar_wh < 0) {
        return NAN;
    }
    return net > 0 ? battery_wh / net : INFINITY;
}
