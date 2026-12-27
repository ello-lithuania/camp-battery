(ns camp-battery.core-test
  (:require [clojure.test :refer [deftest is]]
            [camp-battery.core :as c]))

(defn- near? [a b] (< (abs (- a b)) 1e-7))

(deftest battery
  (is (near? 960 (c/battery-wh 100 12)))
  (is (near? 600 (c/battery-wh 100 12 50)))
  (doseq [bad [[0 12] [100 0] [100 12 0] [100 12 101] [##NaN 12]]]
    (is (thrown? clojure.lang.ExceptionInfo (apply c/battery-wh bad)))))

(deftest loads
  (is (= {:name "light" :watts 5.0 :hours 4.0 :quantity 2} (c/parse-load "light:5:4:2")))
  (is (= {:name "tv" :watts 12.5 :hours 2.0 :quantity 1} (c/parse-load "tv:12,5:2")))
  (doseq [bad ["x" ":5:4" "a:b:4" "a:5:25" "a:-5:2" "a:nan:2" "a:inf:2" "a:5:4:0" "a:5:4:1.5" "a:5:4:" "a:5d:4"]]
    (is (thrown? clojure.lang.ExceptionInfo (c/parse-load bad)) bad)))

(deftest days
  (let [r (c/plan 960 [{:name "f" :watts 45 :hours 10} (c/parse-load "l:5:4:2")])]
    (is (near? 490 (:used-wh-per-day r)))
    (is (= ["f" "l"] (map :name (:loads r))))
    (is (near? (/ 960 490.0) (:days r))))
  (is (near? 1 (:days (c/plan 100 [{:name "a" :watts 80 :hours 1}] {:efficiency 80}))))
  (is (nil? (:days (c/plan 100 [{:name "a" :watts 10 :hours 1}] {:solar-wh 10}))))
  (is (thrown? clojure.lang.ExceptionInfo (c/plan 100 [{:name "a" :watts 10 :hours 25}])))
  (is (thrown? clojure.lang.ExceptionInfo (c/plan 100 [] {:efficiency 0}))))
