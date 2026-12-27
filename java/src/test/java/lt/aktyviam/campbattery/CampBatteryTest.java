package lt.aktyviam.campbattery;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.Collections;
import java.util.List;
import lt.aktyviam.campbattery.CampBattery.Load;
import lt.aktyviam.campbattery.CampBattery.Plan;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.function.Executable;

class CampBatteryTest {
    private static void refused(Executable call) {
        assertThrows(IllegalArgumentException.class, call);
    }

    @Test
    void capacity() {
        assertEquals(960, CampBattery.batteryWh(100, 12, 80), 1e-9);
        refused(() -> CampBattery.batteryWh(0, 12, 80));
        refused(() -> CampBattery.batteryWh(100, Double.NaN, 80));
        refused(() -> CampBattery.batteryWh(100, 12, 0));
        refused(() -> CampBattery.batteryWh(100, 12, 101));
        refused(() -> CampBattery.batteryWh(100, 12, Double.NaN));
    }

    @Test
    void parsing() {
        Load light = Load.parse("light:5:4:2");
        assertEquals("light", light.name());
        assertEquals(5, light.watts());
        assertEquals(4, light.hours());
        assertEquals(2, light.quantity());
        Load tv = Load.parse(" tv : 12,5 : 2 ");
        assertEquals("tv", tv.name());
        assertEquals(12.5, tv.watts());
        assertEquals(1, tv.quantity());
        for (String bad : new String[] {"x", ":5:4", "a:b:4", "a:5x:4", "a:5:25", "a:-5:2", "a:nan:2", "a::2",
            "a:5:4:0", "a:5:4:1.5", "a:5:4:"}) {
            refused(() -> Load.parse(bad));
        }
    }

    @Test
    void plans() {
        Plan p = CampBattery.plan(960, List.of(new Load("fridge", 45, 10, 1), Load.parse("light:5:4:2")));
        assertEquals(490, p.usedWh(), 1e-9);
        assertEquals(40, p.rows().get(1), 1e-9);
        assertEquals(960.0 / 490, p.days().getAsDouble(), 1e-9);
        List<Load> one = List.of(new Load("a", 80, 1, 1));
        assertEquals(1, CampBattery.plan(100, one, 80, 0).days().getAsDouble(), 1e-9);
        Plan sunny = CampBattery.plan(100, one, 100, 85);
        assertFalse(sunny.days().isPresent());
        assertEquals(-5, sunny.netWh(), 1e-9);
        refused(() -> CampBattery.plan(0, Collections.emptyList()));
        refused(() -> CampBattery.plan(100, one, 0, 0));
        refused(() -> CampBattery.plan(100, one, 100, -1));
    }
}
