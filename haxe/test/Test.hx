import campbattery.CampBattery;

class Test {
	static var failures = 0;

	static function ok(condition:Bool, what:String):Void {
		if (!condition) {
			failures++;
			Sys.println("FAIL " + what);
		}
	}

	static function near(a:Null<Float>, b:Float, what:String):Void {
		ok(a != null && Math.abs(a - b) <= 1e-8 * Math.max(Math.abs(b), 1), what + ": got " + a);
	}

	static function refused(f:() -> Void, what:String):Void {
		var thrown = false;
		try
			f()
		catch (e:haxe.Exception)
			thrown = true;
		ok(thrown, "accepted " + what);
	}

	static function load(name:String, watts:Float, hours:Float, quantity:Int = 1):Load
		return {name: name, watts: watts, hours: hours, quantity: quantity};

	static function main() {
		near(CampBattery.batteryWh(100, 12, 80), 960, "capacity");
		near(CampBattery.batteryWh(100, 12), 1200, "whole capacity");
		refused(() -> CampBattery.batteryWh(0, 12, 80), "0 Ah");
		refused(() -> CampBattery.batteryWh(100, 0, 80), "0 V");
		refused(() -> CampBattery.batteryWh(100, 12, 0), "0 %");
		refused(() -> CampBattery.batteryWh(100, 12, 101), "101 %");
		refused(() -> CampBattery.batteryWh(100, 12, Math.NaN), "NaN %");
		var light = CampBattery.parseLoad("light:5:4:2");
		ok(light.name == "light" && light.watts == 5 && light.hours == 4 && light.quantity == 2, "light");
		var tv = CampBattery.parseLoad(" tv : 12,5 : 2 ");
		ok(tv.name == "tv" && tv.watts == 12.5 && tv.hours == 2 && tv.quantity == 1, "tv");
		for (bad in ["x", ":5:4", "a:b:4", "a:5x:4", "a:5:25", "a:-5:2", "a:nan:2", "a:inf:2", "a::2", "a:5:4:0", "a:5:4:1.5", "a:5:4:"])
			refused(() -> CampBattery.parseLoad(bad), bad);
		var p = CampBattery.plan(960, [load("fridge", 45, 10), light]);
		near(p.usedWh, 490, "used");
		near(p.rows[1], 40, "second row");
		near(p.days, 960 / 490, "days");
		near(CampBattery.plan(100, [load("a", 80, 1)], 80).days, 1, "inverter");
		var sunny = CampBattery.plan(100, [load("a", 10, 1)], 100, 15);
		ok(sunny.days == null, "sunny days");
		near(sunny.netWh, -5, "sunny net");
		refused(() -> CampBattery.plan(100, [load("a", 10, 25)]), "25 hours");
		refused(() -> CampBattery.plan(0, []), "empty battery");
		refused(() -> CampBattery.plan(100, [], 0), "0 % efficiency");
		refused(() -> CampBattery.plan(100, [], 100, -1), "negative solar");
		Sys.println(failures == 0 ? "ok" : failures + " failed");
		Sys.exit(failures == 0 ? 0 : 1);
	}
}
