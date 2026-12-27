# camp-battery

`camp-battery` estimates how many days a battery or a portable power station lasts at a campsite, with or without a solar panel. It is a small offline command line tool and Python library with no dependencies.

```
$ camp-battery 100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4
fridge                    450 Wh a day
light                      40 Wh a day
Used                      490 Wh a day
From the sun              280 Wh a day
Usable in battery         960 Wh
Lasts about 4.6 days.
```

## Install

You need Python 3.9 or newer.

```
git clone https://github.com/ello-lithuania/camp-battery
cd camp-battery
pip install .
```

## Where to go next

- [Planning a trip](guide.md) explains every number and shows worked examples.
- [Python library](library.md) lists the functions.

The project is free software under the MIT licence. It is maintained by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure. Report mistakes in the [issue tracker](https://github.com/ello-lithuania/camp-battery/issues).
