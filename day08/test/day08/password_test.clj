(ns day08.password-test
  (:require [clojure.test :refer [deftest is run-tests]]
            [clojure.string :as str]
            [day08.password :as p]))

(def example "abcde")

(deftest first-steps-match-the-walkthrough
  (let [;; given
        seed example
        ;; when
        steps (map str/join (take 4 (p/extensions seed)))]
    ;; then
    (is (= ["abcde" "abcdea" "abcdeacb" "abcdeacbedc"] steps))))

(deftest string-after-eleven-steps
  (let [;; given
        seed example
        ;; when
        s (str/join (nth (p/extensions seed) 11))]
    ;; then
    (is (= "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc" s))))

(deftest example-password
  (let [;; given
        seed example
        ;; when
        pw (p/password seed 60 8)]
    ;; then
    (is (= "dceacbed" pw))))

(deftest example-password-after-the-protocol-change
  (let [;; given
        seed example
        start (+ 60 p/protocol-change)
        ;; when
        pw (p/password seed start 8)]
    ;; then
    (is (= "edebcaac" pw))))

(deftest tracing-back-matches-building-the-string
  (let [;; given
        s (str/join (nth (p/extensions example) 60))
        ;; when
        traced (str/join (map #(p/letter-at example %) (range (count s))))]
    ;; then
    (is (= s traced))))

(deftest password-inside-the-seed
  (let [;; given
        seed example
        ;; when
        pw (p/password seed 2 3)]
    ;; then
    (is (= "bcd" pw))))

(deftest parse-input
  (let [;; given
        text "Seed: abcde\nPassword start: 60\nPassword length: 8\n"
        ;; when
        params (p/parse text)]
    ;; then
    (is (= {:seed "abcde" :start 60 :length 8} params))))

(deftest too-short-seed-fails
  (let [;; given
        seed "a"]
    ;; when / then
    (is (thrown? IndexOutOfBoundsException (p/password seed 1 10)))))

(defn -main [& _]
  (let [{:keys [fail error]} (run-tests 'day08.password-test)]
    (shutdown-agents)
    (System/exit (if (zero? (+ fail error)) 0 1))))
