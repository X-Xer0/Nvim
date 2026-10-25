.DEFAULT_GOAL := help
SHELL := /bin/bash
ROOT := $(CURDIR)

.PHONY: help packages install test e2e bench doctor doctor-strict snapshot verify backup rollback parsers themes fonts update clean

help:
	@echo "Minimal IDE for Neovim 0.12"
	@echo
	@echo "  make packages   Install Arch packages (language servers, formatters, fonts; sudo)"
	@echo "  make install    Install plugins/parsers, add kitty fonts include, run tests"
	@echo "  make test       Headless acceptance tests"
	@echo "  make e2e        Real TUI smoke test"
	@echo "  make bench      Startup benchmark"
	@echo "  make doctor     Health report (tools + config)"
	@echo "  make snapshot   Record machine state before changes"
	@echo "  make verify     Verify nothing unrelated on the machine changed"
	@echo "  make rollback   Restore the pre-minimal Neovim dirs"
	@echo "  make parsers    Install/update treesitter parsers"
	@echo "  make themes     Install all five theme plugins"
	@echo "  make fonts      List managed coding fonts"
	@echo "  make update     Update plugins with vim.pack (interactive, review changes)"
	@echo "  make clean      Remove temporary test dirs"
	@echo
	@echo "Docs: README.md, CHEATSHEET.md"
	@echo "Inside Neovim: :ConfigDoctor, :checkhealth, :Aesthetic"

packages:
	bash scripts/install-packages.sh

install:
	bash scripts/install.sh

test:
	bash tests/run.sh

e2e:
	python3 tests/e2e.py

bench:
	bash tests/bench.sh

doctor:
	bash scripts/doctor.sh

doctor-strict:
	bash scripts/doctor.sh --strict

snapshot:
	bash scripts/snapshot-machine.sh

verify:
	bash scripts/verify-machine.sh

backup:
	bash scripts/backup.sh

rollback:
	bash scripts/rollback.sh

parsers:
	nvim --headless +'lua local ok, err = require("features.treesitter").install(); if not ok then error(err) end' +'qa!'

themes:
	nvim --headless +'lua require("features.themes").ensure_all()' +'qa!'

fonts:
	bash scripts/fonts.sh list

update:
	@echo "Updates open a review buffer. Write to confirm, quit to cancel."
	nvim -c 'lua vim.pack.update()'

clean:
	rm -rf -- /tmp/nvim-minimal-test /tmp/nvim-minimal-e2e /tmp/nvim-minimal-bench /tmp/nvim-minimal-doctor
	@echo "Temporary test dirs removed."
