import argparse
import json
import math
import sys

from . import __version__, battery_wh, parse_load, plan


def number(text):
    try:
        value = float(text.replace(",", "."))
    except ValueError:
        value = math.nan
    if not math.isfinite(value):
        raise argparse.ArgumentTypeError(f"not a number: {text}")
    return value


def build_parser():
    p = argparse.ArgumentParser(
        prog="camp-battery",
        description="Work out how many days a battery lasts at a campsite.",
        epilog="example: camp-battery 100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4",
    )
    p.add_argument("capacity", type=number, help="battery capacity in Ah, or in Wh with --wh")
    p.add_argument("--wh", action="store_true", help="the capacity is in Wh, as on power stations")
    p.add_argument("--volts", type=number, default=12.0, help="battery voltage (default 12)")
    p.add_argument("--usable", type=number, default=80.0,
                   help="percent of the capacity you want to use (default 80; often 50 for lead-acid)")
    p.add_argument("--load", action="append", required=True, metavar="NAME:WATTS:HOURS[:QTY]",
                   help="appliance, hours of running a day; may be repeated")
    p.add_argument("--efficiency", type=number, default=100.0,
                   help="percent left after inverter losses, for example 85 (default 100)")
    p.add_argument("--solar", type=number, default=0.0, help="solar panel power in W")
    p.add_argument("--sun", type=number, default=0.0, help="hours of full sun a day")
    p.add_argument("--solar-yield", type=number, default=70.0,
                   help="percent of the panel power reaching the battery (default 70)")
    p.add_argument("--json", action="store_true")
    p.add_argument("--version", action="version", version=__version__)
    return p


def main(argv=None):
    parser = build_parser()
    a = parser.parse_args(argv)
    try:
        if a.solar < 0 or not 0 <= a.sun <= 24 or not 0 <= a.solar_yield <= 100:
            raise ValueError("solar values out of range")
        capacity = battery_wh(a.capacity, 1 if a.wh else a.volts, a.usable)
        r = plan(capacity, [parse_load(x) for x in a.load], a.efficiency, a.solar * a.sun * a.solar_yield / 100)
    except ValueError as e:
        parser.error(str(e))
    if a.json:
        print(json.dumps(r))
        return 0
    for row in r["loads"]:
        print(f"{row['name'][:20]:20} {row['wh_per_day']:8.0f} Wh a day")
    print(f"{'Used':20} {r['used_wh_per_day']:8.0f} Wh a day")
    if r["solar_wh_per_day"]:
        print(f"{'From the sun':20} {r['solar_wh_per_day']:8.0f} Wh a day")
    print(f"{'Usable in battery':20} {r['battery_wh']:8.0f} Wh")
    print("The sun covers the daily use." if r["days"] is None else f"Lasts about {r['days']:.1f} days.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
