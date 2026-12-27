# camp-battery

How long a battery runs camping gear: lights, a cool box, a phone. No dependencies.

```haxe
import campbattery.CampBattery;

var capacity = CampBattery.batteryWh(100, 12, 80); // Ah, volts, usable share in percent
var loads = [
	{name: "fridge", watts: 45.0, hours: 10.0, quantity: 1},
	CampBattery.parseLoad("light:5:4:2") // NAME:WATTS:HOURS[:QUANTITY]
];
var result = CampBattery.plan(capacity, loads);
trace(result.usedWh, result.days); // 490 and about 1.96
```

Inputs that make no sense throw a `haxe.Exception` instead of giving a wrong number.

Source: https://github.com/ello-lithuania/camp-battery

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure, including [car fridges](https://aktyviam.lt/produkto-kategorija/automobiliniai-saldytuvai/) (in Lithuanian). MIT licence.
