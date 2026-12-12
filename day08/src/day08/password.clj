(ns day08.password
  (:require [clojure.string :as str]))

(def protocol-change 100000000000000)

(defn extend-step
  "Step n copies the n letters starting at letter n, reversed, to the end."
  [s n]
  (into s (rseq (subvec s (dec n) (+ (dec n) n)))))

(defn extensions [seed]
  (reductions extend-step (vec seed) (iterate inc 1)))

(defn- length-after [seed-length n]
  (+ seed-length (quot (* n (inc n)) 2)))

(defn- step-appending
  "The step that appends the letter at 0-based position p."
  [seed-length p]
  (let [guess (long (Math/sqrt (* 2.0 (- p seed-length))))]
    (->> (iterate inc (max 1 (dec guess)))
         (drop-while #(<= (length-after seed-length %) p))
         first)))

(defn letter-at
  "Follows the reversed copies back until position p lands in the seed."
  [seed p]
  (let [seed-length (count seed)]
    (loop [p p]
      (if (< p seed-length)
        (nth seed p)
        (let [n (step-appending seed-length p)
              before (length-after seed-length (dec n))
              source (- (* 2 (dec n)) (- p before))]
          (when (>= source before)
            (throw (IndexOutOfBoundsException. (str "seed too short to reach step " n))))
          (recur source))))))

(defn password [seed start length]
  (let [from (dec start)]
    (str/join (map #(letter-at seed %) (range from (+ from length))))))

(defn parse [text]
  (let [[_ seed start length]
        (re-find #"Seed: (\w+)\s+Password start: (\d+)\s+Password length: (\d+)" text)]
    {:seed seed
     :start (parse-long start)
     :length (parse-long length)}))

(defn -main [& [path]]
  (let [{:keys [seed start length]} (parse (slurp (or path "input.txt")))]
    (println "Part 1:" (password seed start length))
    (println "Part 2:" (password seed (+ start protocol-change) length))))
