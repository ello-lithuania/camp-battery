# camp-battery

A small offline command line tool that works out how many days a battery or power station lasts at a campsite.

```
$ camp-battery 100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4
fridge                    450 Wh a day
light                      40 Wh a day
Used                      490 Wh a day
From the sun              280 Wh a day
Usable in battery         960 Wh
Lasts about 4.6 days.
```

- The first number is the capacity in Ah (12 V unless `--volts` says otherwise). With `--wh` it is in Wh, as printed on power stations.
- `--load NAME:WATTS:HOURS[:QUANTITY]`: hours means the time the appliance really runs. A compressor fridge switches on and off, so count only its running hours.
- `--usable`: the share of the capacity you want to use, 80 percent by default. For lead-acid batteries 50 is common.
- `--efficiency`: what is left after inverter losses.
- `--solar`, `--sun`, `--solar-yield`: panel power, hours of full sun and the share that reaches the battery (70 percent by default).
- `--json` for scripts.

The result is an estimate. Cold, battery age and real sunshine change it.

## Install

From source: `pip install .` (Python 3.9 or newer, no dependencies). A snap recipe is in `snap/`.

## R package

```r
install.packages("campbattery", repos = c("https://ello-lithuania.r-universe.dev", "https://cloud.r-project.org"))
library(campbattery)
capacity <- battery_wh(100, 12, usable = 80)        # 960 Wh
use <- daily_use(c(45, 5), c(8, 4), c(1, 2))        # fridge and two lights
days_of_power(capacity, use)                        # 2.4 days
days_of_power(capacity, use, solar_wh = 160)        # 4 days
```

## D library

The same calculations for D programs: `dub add camp-battery`.

```d
import camp_battery;
import std.stdio;

void main()
{
    auto p = plan(batteryWh(100, 12), [Load("fridge", 45, 10), Load("light", 5, 4, 2)]);
    writefln("%.0f Wh a day, %.1f days", p.usedWh, p.days.get);
}
```

## Rust library

The same calculations for Rust programs are in [`rust/`](rust/).

## Java library

The same calculations for Java programs are in [`java/`](java/).

## Windows program

`choco install camp-battery` once the package is approved, or the zip from the [releases](https://github.com/ello-lithuania/camp-battery/releases). The source is in [`chocolatey/`](chocolatey/).

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure. MIT licence.
