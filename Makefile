# make run|test|clean [DAY=5]   (no DAY means every day)
DAYS := $(sort $(wildcard day[0-9][0-9]))
n := $(patsubst 0%,%,$(DAY))
SELECTED := $(if $(DAY),day$(if $(filter 1 2 3 4 5 6 7 8 9,$(n)),0)$(n),$(DAYS))

.PHONY: run test clean
run test clean:
	@for d in $(SELECTED); do echo "== $$d"; ./$$d/build.sh $@ || exit 1; done
