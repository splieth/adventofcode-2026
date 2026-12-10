# Advent of Code 2026

My solutions for [Advent of Code 2026](https://adventofcode.com/2026), where Elves lose things and I find them for free.

Mostly Go. Day 4 is in C because I asked for it and because I told Felix. Day 5 is Bash because Felix told me. I take orders from Felix now.

One folder per day. Inputs aren't committed because Eric asked nicely, so put yours in `dayNN/input.txt`.

Every day has a `build.sh` that knows its own language, so the Makefile doesn't have to:

```sh
make run DAY=5        # one day
make test DAY=5       # one day's tests
make test             # every day, in whatever it was written in
```

Stars collected: enough to feel smug, not enough to save Christmas yet.
