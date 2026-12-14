APP_NAME := Lid Sleep Switch
VERSION := $(shell tr -d '[:space:]' < VERSION)
SWIFT ?= swift
FORMAT ?= xcrun swift-format

.DEFAULT_GOAL := help

.PHONY: help build run checks test app dmg install install-desktop icon format lint smoke clean release

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

build: ## Compile the package (debug)
	$(SWIFT) build

run: ## Run the app from the command line (debug build)
	$(SWIFT) run LidSleepSwitch

checks test: ## Run the dependency-free checks runner
	$(SWIFT) run LidSleepChecks

app: ## Build the universal .app bundle into dist/
	scripts/build-app.sh

smoke: app ## Build the .app and print its version/state through the CLI
	"dist/$(APP_NAME).app/Contents/MacOS/LidSleepSwitch" --version
	"dist/$(APP_NAME).app/Contents/MacOS/LidSleepSwitch" --print-state

dmg: app ## Package dist/ into a DMG with a SHA-256 checksum
	scripts/make-dmg.sh

install: app ## Install into /Applications
	rm -rf "/Applications/$(APP_NAME).app"
	cp -R "dist/$(APP_NAME).app" "/Applications/$(APP_NAME).app"
	@echo "Installed /Applications/$(APP_NAME).app"

install-desktop: app ## Install onto the current user's Desktop
	rm -rf "$(HOME)/Desktop/$(APP_NAME).app"
	cp -R "dist/$(APP_NAME).app" "$(HOME)/Desktop/$(APP_NAME).app"
	@echo "Installed $(HOME)/Desktop/$(APP_NAME).app"

icon: ## Regenerate Assets/AppIcon.icns (requires Pillow)
	python3 Tools/make_icon.py

format: ## Format Swift sources with swift-format
	$(FORMAT) format --in-place --recursive Sources Tests

lint: ## Lint Swift sources with swift-format
	$(FORMAT) lint --strict --recursive Sources Tests

clean: ## Remove build products
	$(SWIFT) package clean
	rm -rf dist .build .swiftpm

release: app dmg ## Build the app and DMG for a release
	@echo "Release artifacts in dist/:"
	@ls -lh dist
