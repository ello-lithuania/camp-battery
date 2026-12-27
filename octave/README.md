# camp-battery for GNU Octave

Work out how much energy a camping battery holds, how much a cool box, lights and chargers use in a day, and how many days the battery lasts with or without a solar panel.

```octave
pkg install https://github.com/ello-lithuania/camp-battery/raw/main/octave/dist/camp-battery-1.0.0.tar.gz
pkg load camp-battery

capacity = battery_wh (100, 12, 80);       # 960 Wh
use = daily_use ([45 5], [8 4], [1 2]);    # cool box and two lights
days_of_power (capacity, use)              # 2.4 days
days_of_power (capacity, use, 160)         # 4 days with a solar panel
```

`help battery_wh` and the other function names explain the arguments. Vectors work wherever they make sense.

Works with Octave 7.1 and newer. Tests: `cd octave; run_tests` (installs the packaged file first).

Made for [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for camping and outdoor gear.
