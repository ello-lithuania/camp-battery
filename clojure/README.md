# camp-battery

How many days a battery lasts at a campsite. Pure Clojure, no dependencies.

```clojure
;; deps.edn
net.clojars.ellolt/camp-battery {:mvn/version "1.0.0"}
```

```clojure
(require '[camp-battery.core :as camp])

(def capacity (camp/battery-wh 100 12 80)) ; Ah, volts, usable share in percent
(def result
  (camp/plan capacity
             [{:name "fridge" :watts 45 :hours 10}
              (camp/parse-load "light:5:4:2")])) ; NAME:WATTS:HOURS[:QUANTITY]

(:used-wh-per-day result) ; 490.0
(:days result)            ; about 1.96
```

Inputs that make no sense throw an `ex-info` instead of giving a wrong number.

Source: https://github.com/ello-lithuania/camp-battery

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure, including [car fridges](https://aktyviam.lt/produkto-kategorija/automobiliniai-saldytuvai/) (in Lithuanian). MIT licence.
