# ViHi Flutter App - common targets
# For update-sdk: if vihi_api uses a git tag ref in pubspec.yaml, bump the ref
# there to pick a newer SDK version; this target refreshes resolution and deps.

.PHONY: all get update-sdk run build clean help

all: help

get: ## Fetch dependencies
	flutter pub get

update-sdk: ## Update vihi_api (vihi-gen-dart) and refresh dependencies
	@echo "Updating vihi_api SDK..."
	flutter pub upgrade vihi_api
	flutter pub get
	@echo "SDK updated successfully."

run: get ## Run the app (default device)
	flutter run

build: get ## Build the app
	flutter build apk

clean: ## Clean build artifacts
	flutter clean

help: ## Show this help
	@grep -E '^(get|update-sdk|run|build|clean|help):.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'
