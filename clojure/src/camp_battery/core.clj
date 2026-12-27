(ns camp-battery.core
  "How long a battery lasts at a campsite."
  (:require [clojure.string :as str]))

(defn battery-wh
  "Energy you can take from a battery, in Wh. usable is a percentage (80 by default)."
  ([amp-hours volts] (battery-wh amp-hours volts 80))
  ([amp-hours volts usable]
   (when-not (and (< 0 amp-hours ##Inf) (< 0 volts ##Inf))
     (throw (ex-info "battery capacity and voltage must be above zero"
                     {:amp-hours amp-hours :volts volts})))
   (when-not (and (< 0 usable) (<= usable 100))
     (throw (ex-info "usable share must be above 0 and at most 100" {:usable usable})))
   (/ (* (double amp-hours) volts usable) 100)))

(defn- number [text]
  (let [t (str/replace (str/trim text) "," ".")]
    (when (re-matches #"[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?" t)
      (parse-double t))))

(defn- check-load [{:keys [watts hours quantity] :or {quantity 1} :as load}]
  (when-not (and (number? watts) (number? hours) (integer? quantity)
                 (<= 0 watts) (< watts ##Inf) (<= 0 hours 24) (<= 1 quantity))
    (throw (ex-info "load out of range" {:load load})))
  (assoc load :quantity quantity))

(defn parse-load
  "Read NAME:WATTS:HOURS or NAME:WATTS:HOURS:QUANTITY into a map."
  [text]
  (let [[label watts hours quantity :as parts] (str/split text #":" -1)]
    (when (or (not (<= 3 (count parts) 4)) (str/blank? label))
      (throw (ex-info "write a load as NAME:WATTS:HOURS[:QUANTITY]" {:text text})))
    (check-load {:name (str/trim label)
                 :watts (number watts)
                 :hours (number hours)
                 :quantity (if quantity (parse-long (str/trim quantity)) 1)})))

(defn plan
  "Daily use of each load and the days the battery lasts.

  Options: :efficiency (percent, 100 by default) covers losses in an inverter or
  converter; :solar-wh is the energy a panel gives in a day.
  :days is nil when the sun gives at least as much as is used."
  ([capacity-wh loads] (plan capacity-wh loads {}))
  ([capacity-wh loads {:keys [efficiency solar-wh] :or {efficiency 100 solar-wh 0}}]
   (when-not (and (< 0 efficiency) (<= efficiency 100))
     (throw (ex-info "efficiency must be above 0 and at most 100" {:efficiency efficiency})))
   (when-not (<= 0 solar-wh)
     (throw (ex-info "solar energy cannot be negative" {:solar-wh solar-wh})))
   (let [rows (mapv (fn [load]
                      (let [{:keys [watts hours quantity]} (check-load load)]
                        {:name (:name load)
                         :wh-per-day (/ (* (double watts) hours quantity 100) efficiency)}))
                    loads)
         used (reduce + 0.0 (map :wh-per-day rows))
         net (- used solar-wh)]
     {:loads rows
      :used-wh-per-day used
      :solar-wh-per-day solar-wh
      :battery-wh capacity-wh
      :days (when (pos? net) (/ capacity-wh net))})))
