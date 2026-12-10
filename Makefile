APM_HOME := $(HOME)/.apm
APM_GENERATED := $(APM_HOME)/apm.yml $(APM_HOME)/apm.lock.yaml $(APM_HOME)/apm_modules
SKILL_DIRS := $(HOME)/.agents/skills $(HOME)/.claude/skills
NIX := /nix/var/nix/profiles/default/bin/nix
ifeq ($(shell uname -s),Darwin)
# Rex.app is installed by hand, and its CLI is on PATH only inside Rex.
REX := /Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex
else
REX := $(HOME)/.local/bin/rex
endif

.PHONY: init
init:
	test -x $(NIX) || curl --proto '=https' --tlsv1.2 -sSf -L https://nixos.org/nix/install | sh
	sudo $(NIX) --extra-experimental-features "nix-command flakes" run --inputs-from . darwin#darwin-rebuild -- switch --flake .#host
	PATH=/etc/profiles/per-user/$(USER)/bin:$$PATH $(MAKE) agents skills

.PHONY: build
build:
ifeq ($(shell uname -s),Darwin)
	sudo darwin-rebuild switch --flake .#host
	test ! -x "$(REX)" || scripts/rex-reload.sh "$(REX)"
else
	nix --extra-experimental-features "nix-command flakes" run --inputs-from . home-manager -- switch --flake .
endif
	$(MAKE) agents skills

.PHONY: vm-create
vm-create:
	test -n "$(NAME)" || { echo "Usage: make vm-create NAME=<machine>"; exit 1; }
	orb create --isolated --isolate-network ubuntu:noble $(NAME)
# Only shells inside Ghostty have TERMINFO pointing at its terminfo, so read it from the app.
	set -o pipefail; infocmp -A /Applications/Ghostty.app/Contents/Resources/terminfo -x xterm-ghostty | orb -m $(NAME) tic -x -
	orb -m $(NAME) bash -c "$$(cat $(CURDIR)/scripts/vm-bootstrap.sh)" vm-bootstrap "$$(git branch --show-current)"

.PHONY: agents
agents: export PATH := $(HOME)/.local/bin:$(PATH)
agents:
	test -x $(HOME)/.local/bin/claude || curl -fsSL https://claude.ai/install.sh | bash
	test -x $(HOME)/.local/bin/codex || curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
	test -x "$(HOME)/.local/bin/agy" || bash -o pipefail -c 'curl -fsSL https://antigravity.google/cli/install.sh | bash'
# The pi installer has no non-interactive option: it waits for keys on /dev/tty and then starts pi.
# Without a controlling terminal it installs with its defaults instead.
	test -x $(HOME)/.local/bin/pi || curl -fsSL https://pi.dev/install.sh | perl -MPOSIX=setsid -e 'setsid; exec @ARGV' sh

.PHONY: check
check:
	@echo "Checking flake"
	nix flake check --print-build-logs

.PHONY: skills
skills:
	rm -rf $(SKILL_DIRS) $(APM_GENERATED)
	apm install --global "$(CURDIR)/agents" --target agent-skills,claude
	test ! -x "$(REX)" || "$(REX)" --autostart=false skill setup
