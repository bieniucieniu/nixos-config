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
