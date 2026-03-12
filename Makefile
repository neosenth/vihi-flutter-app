# ViHi Flutter App - common targets
# For update-sdk: if vihi_api uses a git tag ref in pubspec.yaml, bump the ref
# there to pick a newer SDK version; this target refreshes resolution and deps.

.PHONY: all get update-sdk run build clean help \
	shorebird-release-android shorebird-release-ios shorebird-patch-android shorebird-patch-ios

all: help

FLUTTER_VER   := 3.41.4
DART_DEFINES  := --dart-define=APP_ENV=production --dart-define=ENFORCE_RELEASE_CHECKS=true

get: ## Fetch dependencies
	flutter pub get

VIHI_GEN_DART_URL := https://git.xsenth.com/neosenth/vihi-gen-dart.git

update-sdk: ## Update vihi_api (vihi-gen-dart) to latest tag and refresh dependencies
	@echo "Fetching latest vihi-gen-dart tag..."
	@LATEST=$$(git ls-remote --tags "$(VIHI_GEN_DART_URL)" 2>/dev/null | sed 's|.*refs/tags/||' | grep -v '\^{}' | sort -V | tail -1); \
	if [ -z "$$LATEST" ]; then echo "Error: Could not fetch latest tag from $(VIHI_GEN_DART_URL)"; exit 1; fi; \
	echo "Latest tag: $$LATEST"; \
	sed -i.bak "s/ref: v[0-9][0-9.]*/ref: $$LATEST/" pubspec.yaml && rm -f pubspec.yaml.bak; \
	echo "Updating vihi_api SDK..."; \
	flutter pub get; \
	echo "SDK updated successfully."

run: get ## Run the app (default device)
	flutter run

build: get ## Build the app
	flutter build apk

clean: ## Clean build artifacts
	flutter clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-28s\033[0m %s\n", $$1, $$2}'

# ── Shorebird (OTA code push) ───────────────────────────────────────────

shorebird-release-android: ## Create Shorebird release (Android)
	shorebird release android --flutter-version=$(FLUTTER_VER) -- $(DART_DEFINES)

shorebird-release-ios: ## Create Shorebird release (iOS)
	shorebird release ios --flutter-version=$(FLUTTER_VER) -- $(DART_DEFINES)

shorebird-patch-android: ## Push Shorebird patch (Android)
	shorebird patch android -- $(DART_DEFINES)

shorebird-patch-ios: ## Push Shorebird patch (iOS)
	shorebird patch ios -- $(DART_DEFINES)
