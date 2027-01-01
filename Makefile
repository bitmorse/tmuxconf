# tmuxconf - install with symlinks so `git pull` updates everything in place.
#
#   make install    link config + helpers into $HOME, reload tmux
#   make update     git pull, then install
#   make uninstall  remove the links (restores nothing; backups stay as *.bak.*)
#   make check      show tmux version and which features it supports

REPO    := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
BIN_DIR ?= $(HOME)/.local/bin

# target:source pairs (source is relative to the repo)
LINKS := \
  $(HOME)/.tmux.conf:tmux.conf \
  $(HOME)/.tmux/tmuxconf:. \
  $(BIN_DIR)/tmux-help:bin/tmux-help \
  $(BIN_DIR)/img-test:bin/img-test

.PHONY: install update uninstall reload check

install: check
	@mkdir -p $(HOME)/.tmux $(BIN_DIR)
	@# tmux also reads these, so an old one would mix with our config
	@for old in "$(HOME)/.config/tmux/tmux.conf" "$${XDG_CONFIG_HOME:-$(HOME)/.config}/tmux/tmux.conf"; do \
	  if [ -e "$$old" ] || [ -L "$$old" ]; then \
	    bak="$$old.bak.$$(date +%Y%m%d-%H%M%S)"; \
	    mv "$$old" "$$bak"; echo "  disabled old config $$old -> $$bak"; \
	  fi; \
	done
	@[ ! -e /etc/tmux.conf ] || echo "  note: /etc/tmux.conf exists and is loaded before this config"
	@for pair in $(LINKS); do \
	  dst="$${pair%%:*}"; src="$$(readlink -f "$(REPO)/$${pair#*:}")"; \
	  if [ -L "$$dst" ]; then \
	    ln -sfn "$$src" "$$dst"; \
	  elif [ -e "$$dst" ]; then \
	    bak="$$dst.bak.$$(date +%Y%m%d-%H%M%S)"; \
	    mv "$$dst" "$$bak"; echo "  backed up $$dst -> $$bak"; \
	    ln -s "$$src" "$$dst"; \
	  else \
	    ln -s "$$src" "$$dst"; \
	  fi; \
	  echo "  linked $$dst -> $$src"; \
	done
	@case ":$$PATH:" in *":$(BIN_DIR):"*) ;; \
	  *) echo "  note: $(BIN_DIR) is not in PATH, so tmux-help/img-test won't run by name";; esac
	@$(MAKE) --no-print-directory reload
	@echo "Done. Press Ctrl-b h inside tmux for the cheatsheet."

update:
	git -C $(REPO) pull --ff-only
	@$(MAKE) --no-print-directory install

reload:
	@if tmux list-sessions >/dev/null 2>&1; then \
	  tmux source-file $(HOME)/.tmux.conf && echo "  reloaded running tmux"; \
	else echo "  tmux not running; config applies next time it starts"; fi

uninstall:
	@for pair in $(LINKS); do \
	  dst="$${pair%%:*}"; \
	  if [ -L "$$dst" ] && case "$$(readlink "$$dst")" in $(REPO)*) true;; *) false;; esac; then \
	    rm "$$dst"; echo "  removed $$dst"; \
	  fi; \
	done

check:
	@for f in $(REPO)/bin/* $(REPO)/scripts/*; do [ -x "$$f" ] || chmod +x "$$f"; done
	@command -v tmux >/dev/null || { echo "tmux is not installed (e.g. sudo apt install tmux)"; exit 1; }
	@echo "$$(tmux -V)"
	@$(REPO)/scripts/version-ge 3.2 || echo "  note: tmux < 3.2: help and URL view open in a window, not a popup"
	@$(REPO)/scripts/version-ge 3.3 || echo "  note: tmux < 3.3: image passthrough skipped"
	@$(REPO)/scripts/version-ge 3.4 || echo "  note: tmux < 3.4: hyperlinks, sixel images and the + button skipped"
