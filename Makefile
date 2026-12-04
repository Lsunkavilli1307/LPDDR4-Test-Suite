# Shortcuts for common tasks. Run on the Jetson Nano unless noted.
SHELL := /bin/bash
RUN   := sudo ./lpddr4-test

.PHONY: help setup emctool check list smoke standard soak import lint clean

help:            ## show this help
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

setup:           ## one-time board setup (packages, headers, emctool)
	sudo scripts/setup_board.sh

emctool:         ## build the emctool kernel module
	scripts/build_emctool.sh

check:           ## readiness report
	$(RUN) check

list:            ## list all tests
	./lpddr4-test list

smoke:           ## run the smoke profile (~15 min)
	$(RUN) run --profile smoke

standard:        ## run the standard profile
	$(RUN) run --profile standard

soak:            ## run the soak profile (a day or more)
	$(RUN) run --profile soak

import:          ## regenerate catalog and test READMEs from the spreadsheet (any machine)
	python3 tools/import_xlsx.py

lint:            ## shellcheck + syntax checks (any machine)
	shellcheck -x lib/*.sh scripts/*.sh tests/*/*/test.sh
	python3 -m py_compile lpddr4-test tools/import_xlsx.py
	./lpddr4-test list > /dev/null
	./lpddr4-test run --all --include-manual --dry-run > /dev/null

clean:           ## remove emctool build output
	$(MAKE) -C kernel/emctool clean || true
