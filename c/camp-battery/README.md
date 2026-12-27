# camp-battery for C

Work out the daily use of the loads in a van or tent and the days a battery lasts. Useful in battery monitors and small displays for campers.

One header and one source file, C99, no memory allocation and no dependencies besides `math.h`.

## Install

```sh
idf.py add-dependency "ello-lithuania/camp-battery^1.0.0"
```

Outside ESP-IDF, add `camp_battery.c` and `include/camp_battery.h` to your project, or use the CMake file.

## Example

```c
#include <stdio.h>
#include "camp_battery.h"

const cb_load_t loads[] = {
    {45, 8, 1}, /* fridge: the compressor runs about 8 hours a day */
    {5, 4, 2},  /* two lamps */
};
double battery = cb_battery_wh(100, 12.8, 80);
double used = cb_used_wh(loads, 2, 100);

printf("Used per day: %.0f Wh\n", used);
printf("Without sun the battery lasts %.1f days\n", cb_days(battery, used, 0));
```

A complete ESP-IDF project is in `examples/basic`. All functions are described in [the header](include/camp_battery.h).

## Licence

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure, including [car fridges](https://aktyviam.lt/produkto-kategorija/automobiliniai-saldytuvai/) (in Lithuanian). MIT licence.
