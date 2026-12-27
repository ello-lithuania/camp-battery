# Planning a trip

## 1. Energy in the battery

`usable Wh = Ah x V x usable share`

A 100 Ah battery at 12 V holds 1200 Wh. By default the tool counts 80 percent of it, which is 960 Wh. Emptying a lead-acid battery deeply shortens its life, so 50 percent is a common choice there. Compare the first example on the overview page with `--usable 50`:

```
$ camp-battery 100 --usable 50 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4
fridge                    450 Wh a day
light                      40 Wh a day
Used                      490 Wh a day
From the sun              280 Wh a day
Usable in battery         600 Wh
Lasts about 2.9 days.
```

Power stations have the capacity printed in Wh. Use `--wh`:

```
$ camp-battery 500 --wh --load fridge:45:10
fridge                    450 Wh a day
Used                      450 Wh a day
Usable in battery         400 Wh
Lasts about 0.9 days.
```

## 2. Energy you use

`Wh a day = watts x hours x quantity`

Write each appliance as `NAME:WATTS:HOURS` or `NAME:WATTS:HOURS:QUANTITY`. `light:5:4:2` means two lights of 5 W, four hours each.

Hours means the time the appliance really runs. A compressor fridge switches on and off, so a fridge that is plugged in all day may run for only part of it. The running time depends on the weather and on how often the lid is opened. If you can, measure it with a watt meter at home.

## 3. Losses

An inverter that makes mains voltage from the battery uses some energy itself. `--efficiency 85` means that 85 percent of the energy reaches the appliance:

```
$ camp-battery 100 --load laptop:60:3 --efficiency 85
laptop                    212 Wh a day
Used                      212 Wh a day
Usable in battery         960 Wh
Lasts about 4.5 days.
```

Appliances connected straight to 12 V do not need this option.

## 4. Sun

`Wh from the sun = panel watts x hours of full sun x yield`

`--sun` is the number of hours of full sun, not the hours of daylight. `--solar-yield` is the share that reaches the battery, 70 percent unless you change it. If the sun gives at least as much as you use, the battery does not run down:

```
$ camp-battery 100 --load light:5:4:2 --solar 100 --sun 4
light                      40 Wh a day
Used                       40 Wh a day
From the sun              280 Wh a day
Usable in battery         960 Wh
The sun covers the daily use.
```

## What the estimate leaves out

Cold weather, battery age and clouds all change the result, usually for the worse. Leave a reserve, above all if you depend on the battery for medicine or for starting the car.

## Common questions

**My battery is 24 V.** Add `--volts 24`.

**The appliance shows amps, not watts.** Multiply the amps by the voltage: 4 A at 12 V is 48 W.

**Can I use the result in a script?** Add `--json`.
