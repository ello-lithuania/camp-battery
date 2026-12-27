# camp-battery for Java

How many days a camping battery lasts for a list of devices, with inverter losses and solar charging. No dependencies. Java 11 or newer.

```xml
<dependency>
  <groupId>io.github.ello-lithuania</groupId>
  <artifactId>camp-battery</artifactId>
  <version>1.0.0</version>
</dependency>
```

```java
import lt.aktyviam.campbattery.CampBattery;

double capacity = CampBattery.batteryWh(100, 12, 80);
CampBattery.Plan plan = CampBattery.plan(capacity,
        List.of(CampBattery.Load.parse("fridge:45:10"), CampBattery.Load.parse("light:5:4:2")));
plan.usedWh(); // 490 Wh a day
plan.days();   // about 1.96 days
```

Impossible values throw an `IllegalArgumentException`. Run the tests with `mvn verify`.

Made by [aktyviam.lt](https://aktyviam.lt/). MIT licence.
