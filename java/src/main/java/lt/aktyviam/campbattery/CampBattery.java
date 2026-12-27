package lt.aktyviam.campbattery;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.OptionalDouble;
import java.util.regex.Pattern;

/**
 * Battery planning for a camping trip. Impossible values throw an
 * {@link IllegalArgumentException}.
 */
public final class CampBattery {
    private static final String FORMAT = "expected NAME:WATTS:HOURS[:QUANTITY]";
    private static final Pattern NUMBER = Pattern.compile("[0-9]+([.,][0-9]+)?");
    private static final Pattern COUNT = Pattern.compile("[0-9]{1,9}");

    private CampBattery() {
    }

    /**
     * Usable watt-hours of a battery.
     *
     * @param ampHours capacity in ampere-hours
     * @param volts nominal voltage
     * @param usablePercent share you allow to be drained, above 0 and at most 100
     * @return watt-hours
     */
    public static double batteryWh(double ampHours, double volts, double usablePercent) {
        ensure(ampHours > 0 && finite(ampHours) && volts > 0 && finite(volts),
                "capacity and voltage must be greater than zero");
        ensure(usablePercent > 0 && usablePercent <= 100, "usable share must be above 0 and at most 100");
        return ampHours * volts * usablePercent / 100;
    }

    /**
     * Daily use of devices run straight from the battery, without solar charging.
     *
     * @param capacityWh usable watt-hours of the battery
     * @param loads the devices
     * @return the plan
     */
    public static Plan plan(double capacityWh, List<Load> loads) {
        return plan(capacityWh, loads, 100, 0);
    }

    /**
     * Daily use and the number of days the battery lasts.
     *
     * @param capacityWh usable watt-hours of the battery
     * @param loads the devices
     * @param efficiencyPercent 100 for devices run straight from the battery, lower behind an inverter
     * @param solarWh watt-hours a panel puts back in a day
     * @return the plan
     */
    public static Plan plan(double capacityWh, List<Load> loads, double efficiencyPercent, double solarWh) {
        ensure(capacityWh > 0 && finite(capacityWh), "capacity must be greater than zero");
        ensure(efficiencyPercent > 0 && efficiencyPercent <= 100, "efficiency must be above 0 and at most 100");
        ensure(solarWh >= 0 && finite(solarWh), "solar must be zero or more");
        List<Double> rows = new ArrayList<>();
        double used = 0;
        for (Load load : loads) {
            double row = load.watts() * load.hours() * load.quantity() * 100 / efficiencyPercent;
            rows.add(row);
            used += row;
        }
        return new Plan(rows, used, used - solarWh, capacityWh);
    }

    private static boolean finite(double value) {
        return !Double.isNaN(value) && !Double.isInfinite(value);
    }

    private static void ensure(boolean ok, String message) {
        if (!ok) {
            throw new IllegalArgumentException(message);
        }
    }

    /** One device and how it is used in a day. */
    public static final class Load {
        private final String name;
        private final double watts;
        private final double hours;
        private final int quantity;

        /**
         * Creates a device.
         *
         * @param name name, not empty
         * @param watts power in watts, zero or more
         * @param hours hours of use a day, from 0 to 24
         * @param quantity how many of them, at least 1
         */
        public Load(String name, double watts, double hours, int quantity) {
            ensure(!name.isEmpty(), "the name is empty");
            ensure(watts >= 0 && finite(watts), "watts must be zero or more");
            ensure(hours >= 0 && hours <= 24, "hours must be from 0 to 24");
            ensure(quantity >= 1, "quantity must be at least 1");
            this.name = name;
            this.watts = watts;
            this.hours = hours;
            this.quantity = quantity;
        }

        /**
         * Reads {@code NAME:WATTS:HOURS[:QUANTITY]}; decimal commas are accepted.
         *
         * @param text for example {@code light:5:4:2}
         * @return the device
         */
        public static Load parse(String text) {
            String[] parts = text.split(":", -1);
            ensure(parts.length == 3 || parts.length == 4, FORMAT);
            int quantity = 1;
            if (parts.length == 4) {
                String count = parts[3].trim();
                ensure(COUNT.matcher(count).matches(), FORMAT);
                quantity = Integer.parseInt(count);
            }
            return new Load(parts[0].trim(), number(parts[1]), number(parts[2]), quantity);
        }

        private static double number(String text) {
            String trimmed = text.trim();
            ensure(NUMBER.matcher(trimmed).matches(), FORMAT);
            return Double.parseDouble(trimmed.replace(',', '.'));
        }

        /**
         * Name of the device.
         *
         * @return the name
         */
        public String name() {
            return name;
        }

        /**
         * Power of one device.
         *
         * @return watts
         */
        public double watts() {
            return watts;
        }

        /**
         * Hours of use a day.
         *
         * @return hours
         */
        public double hours() {
            return hours;
        }

        /**
         * How many such devices there are.
         *
         * @return the quantity
         */
        public int quantity() {
            return quantity;
        }
    }

    /** Result of {@link CampBattery#plan(double, List, double, double)}. */
    public static final class Plan {
        private final List<Double> rows;
        private final double usedWh;
        private final double netWh;
        private final double capacityWh;

        private Plan(List<Double> rows, double usedWh, double netWh, double capacityWh) {
            this.rows = Collections.unmodifiableList(rows);
            this.usedWh = usedWh;
            this.netWh = netWh;
            this.capacityWh = capacityWh;
        }

        /**
         * Daily watt-hours of every device, in the order they were given.
         *
         * @return an unmodifiable list
         */
        public List<Double> rows() {
            return rows;
        }

        /**
         * Watt-hours taken from the battery in a day.
         *
         * @return watt-hours
         */
        public double usedWh() {
            return usedWh;
        }

        /**
         * The same after solar charging; negative when solar covers more than the use.
         *
         * @return watt-hours
         */
        public double netWh() {
            return netWh;
        }

        /**
         * Days until the battery is empty.
         *
         * @return days, or empty when solar covers the use
         */
        public OptionalDouble days() {
            return netWh > 0 ? OptionalDouble.of(capacityWh / netWh) : OptionalDouble.empty();
        }
    }
}
