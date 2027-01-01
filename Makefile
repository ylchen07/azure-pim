ICHOR_VERSION ?= 0.24.0
VERSION ?= 0.1.2
ICHOR := ./bin/ichor

UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_S),Darwin)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-darwin-arm64
else ifeq ($(UNAME_M),aarch64)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-arm64
else ifeq ($(UNAME_M),arm64)
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-arm64
else
  ICHOR_ASSET := ichor-$(ICHOR_VERSION)-linux-x64
endif

.PHONY: setup check test build dist clean

setup:
	@mkdir -p bin
	@echo "Downloading $(ICHOR_ASSET)..."
	@curl -fsSL "https://github.com/yetone/ichor/releases/download/v$(ICHOR_VERSION)/$(ICHOR_ASSET)" -o "$(ICHOR)"
	@chmod +x "$(ICHOR)"
	@rm -rf runtime std
	@curl -fsSL "https://github.com/yetone/ichor/archive/refs/tags/v$(ICHOR_VERSION).tar.gz" | \
		tar -xz --strip-components=1 "ichor-$(ICHOR_VERSION)/runtime" "ichor-$(ICHOR_VERSION)/std"
	@$(ICHOR) --version

check:
	@$(ICHOR) check azure_pim.ichor

test:
	@$(ICHOR) test azure_pim.ichor

build:
	@mkdir -p bin
	@PATH=/nonexistent $(ICHOR) build azure_pim.ichor -o bin/azure-pim

dist: check test
	@mkdir -p dist
	@PATH=/nonexistent $(ICHOR) build azure_pim.ichor --target macos-arm64 -o dist/azure-pim-$(VERSION)-darwin-arm64
	@PATH=/nonexistent $(ICHOR) build azure_pim.ichor --target linux-x64   -o dist/azure-pim-$(VERSION)-linux-x64
	@PATH=/nonexistent $(ICHOR) build azure_pim.ichor --target linux-arm64 -o dist/azure-pim-$(VERSION)-linux-arm64
	@cd dist && (shasum -a 256 azure-pim-$(VERSION)-* > SHA256SUMS.txt 2>/dev/null || sha256sum azure-pim-$(VERSION)-* > SHA256SUMS.txt)
	@ls -lh dist/

clean:
	@rm -rf bin/azure-pim dist
