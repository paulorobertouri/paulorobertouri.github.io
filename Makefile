SHELL := /bin/bash

.PHONY: help serve check

help:
	@echo "paulorobertouri.github.io"
	@echo ""
	@echo "Static HTML/CSS portfolio site (no build step required)."
	@echo ""
	@echo "  make serve  Start a local static preview server on port 8080"
	@echo "  make check  Validate site structure, local references, and published app bundles"

serve:
	@python3 -m http.server 8080

check:
	@node ./scripts/validate-site.mjs
