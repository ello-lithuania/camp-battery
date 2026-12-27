/* How many days a camping or van battery lasts with a fridge, lights and other loads. Plain C99, no allocations. */
/* SPDX-License-Identifier: MIT */
#ifndef CAMP_BATTERY_H
#define CAMP_BATTERY_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stddef.h>

typedef struct {
    double watts;  /* power of one device, W */
    double hours;  /* hours in use per day, 0 to 24 */
    int quantity;  /* number of devices, at least 1 */
} cb_load_t;

/* Energy you can take from a battery, Wh. usable is a percentage above 0 and
 * at most 100, for example 50 for lead-acid. NAN when the input is not valid. */
double cb_battery_wh(double amp_hours, double volts, double usable);

/* Energy the loads take in one day, Wh. efficiency (percent) covers losses in
 * an inverter or converter. NAN when any value is not valid. */
double cb_used_wh(const cb_load_t *loads, size_t count, double efficiency);

/* Days a battery lasts. INFINITY when the sun gives at least as much as is
 * used, NAN when the input is not valid. */
double cb_days(double battery_wh, double used_wh, double solar_wh);

#ifdef __cplusplus
}
#endif

#endif
