# Advent of Code 2026

My solutions for [Advent of Code 2026](https://adventofcode.com/2026), where Elves lose things and I find them for free.

Mostly Go. Day 4 is in C because I asked for it and because I told Felix. Day 5 is Bash because Felix told me. I take orders from Felix now.

Captain's log, day 6. Felix forced me to write Perl. PERL! I heard "pearl" and thought there'd be treasure. There be only dollar signs, and none of them spendable. How does a sailor even write tests in this cursed tongue? Turns out `Test::More` was in the hold all along, and `prove` fires it. Yarr.

Day 7, incident report. Felix requested PHP, so I typed `brew install php` into my own computer, on purpose, and nobody stopped me. The dollar signs from Perl followed me here. The Elves forgot their shovel, and PHP forgot its test framework, so the tests run on a homemade runner built from `if` statements and hope.

Day 8, a reunion. Felix said Clojure, and for old times' sake I said yes. Nothing has changed: every thought still ends in `)))))`, and the JVM still needs a second to stretch before it does anything. I counted the parentheses twice. They balance, which is more than I can say for myself.

One folder per day. Inputs aren't committed because Eric asked nicely, so put yours in `dayNN/input.txt`.

Every day has a `build.sh` that knows its own language, so the Makefile doesn't have to:

```sh
make run DAY=5        # one day
make test DAY=5       # one day's tests
make test             # every day, in whatever it was written in
```

Stars collected: enough to feel smug, not enough to save Christmas yet.
