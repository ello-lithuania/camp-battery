/// How long a battery runs camping gear: lights, a cool box, a phone.
module camp_battery;

import std.exception : enforce;
import std.math : isFinite;
import std.typecons : Nullable;

/// One device and how it is used in a day.
struct Load
{
    string name;
    double watts;
    double hours;
    int quantity = 1;
}

/// Daily use of one load, in watt-hours.
struct Row
{
    Load load;
    double wh;
}

/// Result of `plan`.
struct Plan
{
    Row[] rows;
    /// Watt-hours taken from the battery in a day.
    double usedWh;
    /// The same after solar charging; negative when solar covers more than the use.
    double netWh;
    /// Days until the battery is empty; null when solar covers the use.
    Nullable!double days;
}

/// Usable watt-hours of a battery; `usablePercent` is the share you allow to be drained.
double batteryWh(double ampHours, double volts, double usablePercent = 80) @safe
{
    enforce(isFinite(ampHours) && ampHours > 0 && isFinite(volts) && volts > 0,
        "capacity and voltage must be greater than zero");
    enforce(usablePercent > 0 && usablePercent <= 100, "usable share must be above 0 and at most 100");
    return ampHours * volts * usablePercent / 100;
}

/// Reads `NAME:WATTS:HOURS[:QUANTITY]`; decimal commas are accepted.
Load parseLoad(string text) @safe
{
    import std.array : replace, split;
    import std.conv : to;
    import std.string : strip;

    auto parts = text.split(":");
    enforce(parts.length == 3 || parts.length == 4, "expected NAME:WATTS:HOURS[:QUANTITY]");
    auto load = Load(parts[0].strip, parts[1].strip.replace(",", ".").to!double,
        parts[2].strip.replace(",", ".").to!double, parts.length == 4 ? parts[3].strip.to!int : 1);
    check(load);
    return load;
}

private void check(const Load l) @safe
{
    enforce(l.name.length > 0, "the name is empty");
    enforce(isFinite(l.watts) && l.watts >= 0, "watts must be zero or more");
    enforce(l.hours >= 0 && l.hours <= 24, "hours must be from 0 to 24");
    enforce(l.quantity >= 1, "quantity must be at least 1");
}

/// Daily use and the number of days the battery lasts.
Plan plan(double capacityWh, const Load[] loads, double efficiencyPercent = 100, double solarWh = 0) @safe
{
    enforce(isFinite(capacityWh) && capacityWh > 0, "capacity must be greater than zero");
    enforce(efficiencyPercent > 0 && efficiencyPercent <= 100, "efficiency must be above 0 and at most 100");
    enforce(isFinite(solarWh) && solarWh >= 0, "solar must be zero or more");

    Plan result;
    result.usedWh = 0;
    foreach (l; loads)
    {
        check(l);
        immutable wh = l.watts * l.hours * l.quantity * 100 / efficiencyPercent;
        result.rows ~= Row(l, wh);
        result.usedWh += wh;
    }
    result.netWh = result.usedWh - solarWh;
    if (result.netWh > 0)
        result.days = capacityWh / result.netWh;
    return result;
}

unittest
{
    import std.exception : assertThrown;
    import std.math : isClose;

    assert(isClose(batteryWh(100, 12), 960));
    assert(isClose(batteryWh(100, 12, 50), 600));
    assertThrown(batteryWh(0, 12));
    assertThrown(batteryWh(100, 0));
    assertThrown(batteryWh(100, 12, 0));
    assertThrown(batteryWh(100, 12, 101));
    assertThrown(batteryWh(100, 12, double.nan));

    assert(parseLoad("light:5:4:2") == Load("light", 5, 4, 2));
    assert(parseLoad("tv:12,5:2") == Load("tv", 12.5, 2, 1));
    foreach (bad; ["x", ":5:4", "a:b:4", "a:5:25", "a:-5:2", "a:nan:2", "a:inf:2", "a:5:4:0", "a:5:4:1.5"])
        assertThrown(parseLoad(bad), bad);

    auto p = plan(960, [Load("fridge", 45, 10), Load("light", 5, 4, 2)]);
    assert(isClose(p.usedWh, 490));
    assert(isClose(p.days.get, 960.0 / 490));
    assert(isClose(plan(100, [Load("a", 80, 1)], 80).days.get, 1));
    assert(plan(100, [Load("a", 10, 1)], 100, 10).days.isNull);
    assertThrown(plan(100, [Load("a", 10, 25)]));
}
