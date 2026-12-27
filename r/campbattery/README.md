# campbattery

Battery Planning for Camping in R.

```r
install.packages("campbattery", repos = c("https://ello-lithuania.r-universe.dev", "https://cloud.r-project.org"))
library(campbattery)

capacity <- battery_wh(100, 12, usable = 80)        # 960 Wh
use <- daily_use(c(45, 5), c(8, 4), c(1, 2))        # fridge and two lights
days_of_power(capacity, use)                        # 2.4 days
days_of_power(capacity, use, solar_wh = 160)        # 4 days
```

Made for [Aktyviam.lt](https://aktyviam.lt/). Source and issues: https://github.com/ello-lithuania/camp-battery
