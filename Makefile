# fylr plugins are built by fylr-build-plugin
FYLR_BUILD_PLUGIN ?= go run github.com/programmfabrik/fylr-build-plugin@latest

RELEASE_FLAGS = $(if $(RELEASE_TAG),-release "$(RELEASE_TAG)")

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

all: build ## build all

build: ## build the plugin into build/<name>/ — loadable by fylr via plugin.paths
	$(FYLR_BUILD_PLUGIN) build $(RELEASE_FLAGS)

zip: ## build the release zip
	$(FYLR_BUILD_PLUGIN) zip $(RELEASE_FLAGS)

seal: ## build + seal the release zip
	$(FYLR_BUILD_PLUGIN) seal $(RELEASE_FLAGS)

check: ## validate the build tree against the manifest
	$(FYLR_BUILD_PLUGIN) check

clean: ## clean build files
	$(FYLR_BUILD_PLUGIN) clean

.PHONY: help all build zip seal check clean
