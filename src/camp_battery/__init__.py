"""How long a battery lasts at a campsite."""

__version__ = "1.0.0"


def battery_wh(amp_hours, volts, usable=80.0):
    """Energy you can take from a battery, in Wh. usable is a percentage."""
    if amp_hours <= 0 or volts <= 0:
        raise ValueError("battery capacity and voltage must be above zero")
    if not 0 < usable <= 100:
        raise ValueError("usable share must be above 0 and at most 100")
    return amp_hours * volts * usable / 100


def parse_load(text):
    """Read NAME:WATTS:HOURS or NAME:WATTS:HOURS:QUANTITY."""
    parts = text.split(":")
    if len(parts) not in (3, 4) or not parts[0].strip():
        raise ValueError(f"write a load as NAME:WATTS:HOURS[:QUANTITY], not {text!r}")
    try:
        watts, hours = (float(p.replace(",", ".")) for p in parts[1:3])
        quantity = int(parts[3]) if len(parts) == 4 else 1
    except ValueError:
        raise ValueError(f"not a number in {text!r}") from None
    if not (0 <= watts < float("inf")) or not 0 <= hours <= 24 or quantity < 1:
        raise ValueError(f"value out of range in {text!r}")
    return parts[0].strip(), watts, hours, quantity


def plan(capacity_wh, loads, efficiency=100.0, solar_wh=0.0):
    """Daily use of each load and the days the battery lasts.

    efficiency (percent) covers losses in an inverter or converter.
    days is None when the sun gives at least as much as is used.
    """
    if not 0 < efficiency <= 100:
        raise ValueError("efficiency must be above 0 and at most 100")
    if solar_wh < 0:
        raise ValueError("solar energy cannot be negative")
    rows = [(name, w * h * q * 100 / efficiency) for name, w, h, q in loads]
    used = sum(wh for _, wh in rows)
    net = used - solar_wh
    return {
        "loads": [{"name": n, "wh_per_day": wh} for n, wh in rows],
        "used_wh_per_day": used,
        "solar_wh_per_day": solar_wh,
        "battery_wh": capacity_wh,
        "days": capacity_wh / net if net > 0 else None,
    }
