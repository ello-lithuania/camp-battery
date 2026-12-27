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

## Run

```
wasmer run ello-lithuania/camp-battery -- 100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4
```

The tool is a few plain Python files that run on the `python/python` package. It needs no network and reads no files.

Source: https://github.com/ello-lithuania/camp-battery

Made for [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for camping and outdoor gear.
