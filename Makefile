# Name of the flake output to build: thinkpad, wsl or mac-mini.
NIXNAME ?= $(shell hostname)

UNAME := $(shell uname)

.PHONY: switch test

switch:
ifeq ($(UNAME), Darwin)
	sudo darwin-rebuild switch --flake ".#$(NIXNAME)"
else
	sudo nixos-rebuild switch --flake ".#$(NIXNAME)"
endif

test:
ifeq ($(UNAME), Darwin)
	darwin-rebuild build --flake ".#$(NIXNAME)"
else
	sudo nixos-rebuild test --flake ".#$(NIXNAME)"
endif

# Symlink ./dotfiles into ~/.config without nix (home-manager does this itself).
.PHONY: dotfiles
dotfiles:
	mkdir -p $(HOME)/.config
	for d in nvim fish ghostty; do ln -sfn "$(CURDIR)/dotfiles/$$d" "$(HOME)/.config/$$d"; done
	./scripts/gen-fish-completions.sh "$(CURDIR)/dotfiles/fish/completions"
