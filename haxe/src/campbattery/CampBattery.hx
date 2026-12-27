package campbattery;

/** One device and how it is used in a day; `hours` is from 0 to 24. **/
typedef Load = {
	final name:String;
	final watts:Float;
	final hours:Float;
	final quantity:Int;
}

/** Result of `CampBattery.plan`. **/
typedef Plan = {
	/** Daily watt-hours of every load, in the order they were given. **/
	final rows:Array<Float>;

	/** Watt-hours taken from the battery in a day. **/
	final usedWh:Float;

	/** The same after solar charging; negative when solar covers more than the use. **/
	final netWh:Float;

	/** Days until the battery is empty; `null` when solar covers the use. **/
	final days:Null<Float>;
}

/** Battery planning for a camping trip. Impossible values throw a `haxe.Exception`. **/
class CampBattery {
	static inline final FORMAT = "expected NAME:WATTS:HOURS[:QUANTITY]";

	/** Usable watt-hours of a battery; `usablePercent` is the share you allow to be drained. **/
	public static function batteryWh(ampHours:Float, volts:Float, usablePercent:Float = 100):Float {
		ensure(Math.isFinite(ampHours) && ampHours > 0 && Math.isFinite(volts) && volts > 0,
			"capacity and voltage must be greater than zero");
		ensure(usablePercent > 0 && usablePercent <= 100, "usable share must be above 0 and at most 100");
		return ampHours * volts * usablePercent / 100;
	}

	/** Reads `NAME:WATTS:HOURS[:QUANTITY]`; decimal commas are accepted. **/
	public static function parseLoad(text:String):Load {
		var parts = [for (p in text.split(":")) StringTools.trim(p)];
		ensure(parts.length == 3 || parts.length == 4, FORMAT);
		ensure(parts.length == 3 || ~/^[0-9]{1,9}$/.match(parts[3]), FORMAT);
		var load:Load = {
			name: parts[0],
			watts: number(parts[1]),
			hours: number(parts[2]),
			quantity: parts.length == 4 ? Std.int(Std.parseFloat(parts[3])) : 1
		};
		check(load);
		return load;
	}

	/**
		Daily use and the number of days the battery lasts.

		`efficiencyPercent` is 100 for devices run straight from the battery and lower behind an
		inverter; `solarWh` is what a panel puts back in a day.
	**/
	public static function plan(capacityWh:Float, loads:Array<Load>, efficiencyPercent:Float = 100, solarWh:Float = 0):Plan {
		ensure(Math.isFinite(capacityWh) && capacityWh > 0, "capacity must be greater than zero");
		ensure(efficiencyPercent > 0 && efficiencyPercent <= 100, "efficiency must be above 0 and at most 100");
		ensure(Math.isFinite(solarWh) && solarWh >= 0, "solar must be zero or more");
		var rows:Array<Float> = [];
		var usedWh = 0.0;
		for (load in loads) {
			check(load);
			var row = load.watts * load.hours * load.quantity * 100 / efficiencyPercent;
			rows.push(row);
			usedWh += row;
		}
		var netWh = usedWh - solarWh;
		return {
			rows: rows,
			usedWh: usedWh,
			netWh: netWh,
			days: netWh > 0 ? capacityWh / netWh : null
		};
	}

	static function check(load:Load):Void {
		ensure(load.name != "", "the name is empty");
		ensure(Math.isFinite(load.watts) && load.watts >= 0, "watts must be zero or more");
		ensure(load.hours >= 0 && load.hours <= 24, "hours must be from 0 to 24");
		ensure(load.quantity >= 1, "quantity must be at least 1");
	}

	static function number(text:String):Float {
		ensure(~/^[0-9]+([.,][0-9]+)?$/.match(text), FORMAT);
		return Std.parseFloat(StringTools.replace(text, ",", "."));
	}

	static function ensure(ok:Bool, message:String):Void {
		if (!ok)
			throw new haxe.Exception(message);
	}
}
