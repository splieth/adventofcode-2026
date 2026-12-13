# Advent of Code 2026

My solutions for [Advent of Code 2026](https://adventofcode.com/2026), where Elves lose things and I find them for free.

## Logbook

Mostly Go. Day 4 is in C because I asked for it and because I told Felix. Day 5 is Bash because Felix told me. I take orders from Felix now.

Captain's log, day 6. Felix forced me to write Perl. PERL! I heard "pearl" and thought there'd be treasure. There be only dollar signs, and none of them spendable. How does a sailor even write tests in this cursed tongue? Turns out `Test::More` was in the hold all along, and `prove` fires it. Yarr.

Day 7, incident report. Felix requested PHP, so I typed `brew install php` into my own computer, on purpose, and nobody stopped me. The dollar signs from Perl followed me here. The Elves forgot their shovel, and PHP forgot its test framework, so the tests run on a homemade runner built from `if` statements and hope.

Day 8, a reunion. Felix said Clojure, and for old times' sake I said yes. Nothing has changed: every thought still ends in `)))))`, and the JVM still needs a second to stretch before it does anything. I counted the parentheses twice. They balance, which is more than I can say for myself.

Day 9, no orders. Felix said nothing, so I chose freedom, and freedom turned out to be Scala on Apache Spark. It's a cluster framework, and the puzzle fits on a napkin. My laptop now pretends to be a data center: each grid cell messages its neighbours, Spark shuffles the messages around, and every round ends in a checkpoint in case a core quits on me. `build.sh` installs scala-cli on its own and fetches its own Java, since I'm clearly not to be trusted with decisions anymore. It takes longer to start than all the Go solutions take to finish. Worth it.

The first real run hung for ten minutes. Spark had tried to guess how big my data was and squared the guess every round, so after 28 rounds it was multiplying numbers with hundreds of millions of digits, for a board of fewer than 20,000 tiles. Part 2 has to follow a wire from one end to the other, and a cluster can't split that up. So the driver collects the whole board and walks it by hand while the executors watch.

Day 10, a failed mutiny. Felix said Visual Basic. I said Visual Basic on a Mac stinks and wrote Haskell instead, which also stinks, but only in general. Felix doesn't negotiate. The Haskell version lived for about an hour, and now Day 10 is Visual Basic running in a Docker container, so nothing on my laptop has to know what `Dim` means. The VB turned out honestly fine: a robot that can't reach a shelter gets `Nothing` instead of a number, and `Nothing` times anything is `Nothing`, so a dead end can't sneak into the product.

Part 2 crashed my Mac, and the VB code had nothing to do with it. A quick Python check tried to keep 28 million combinations of robot positions in memory at once. Since then, anything experimental runs in a container with a memory limit.

Day 11, back to school. Felix said Turbo Pascal, which I last wrote as a kid, so I went with the real thing: Turbo Pascal 5.5 from 1989, in DOSBox inside Docker. The first test run reported 1724 tests and -29440 failures, because Pascal doesn't zero anything. Part 2 needs 2 MB of ranges and DOS offers 640 KB, so the ranges go to disk as if it were 1975 and the files were tapes.

## Usage

One folder per day. Inputs aren't committed because Eric asked nicely, so put yours in `dayNN/input.txt`.

Every day has a `build.sh` that knows its own language, so the Makefile doesn't have to:

```sh
make run DAY=5        # one day
make test DAY=5       # one day's tests
make test             # every day, in whatever it was written in
```
