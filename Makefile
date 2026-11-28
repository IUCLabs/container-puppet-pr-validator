REGISTRY       := artifactapi.k8s.syd1.au.unkin.net/docker-internal
DISTROS        := $(notdir $(wildcard distros/*))
DEFAULT_BRANCH ?= main

.PHONY: build pre-commit patch minor major
build: $(addprefix build-,$(DISTROS))

pre-commit:
	@uvx pre-commit run --all-files

build-%:
	@set -eu; . ./distros/$*/distro.env; \
	docker build --build-arg "DISTRO=$*" --target image -t "$(REGISTRY)/$$IMAGE:dev-$$TAG_SUFFIX" .

patch minor major:
	@git fetch --quiet --tags origin $(DEFAULT_BRANCH)
	@test "$$(git branch --show-current)" = "$(DEFAULT_BRANCH)" || { echo "ERROR: not on $(DEFAULT_BRANCH)"; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "ERROR: working tree not clean"; exit 1; }
	@test "$$(git rev-parse HEAD)" = "$$(git rev-parse origin/$(DEFAULT_BRANCH))" || { echo "ERROR: HEAD is not origin/$(DEFAULT_BRANCH)"; exit 1; }
	@LATEST=$$(git tag --list 'v*' --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$$' | head -1); \
	NEW=$$(echo "$${LATEST:-v0.0.0}" | sed 's/^v//' | awk -F. -v b=$@ '{ \
		if (b == "major") print "v" ($$1+1) ".0.0"; \
		else if (b == "minor") print "v" $$1 "." ($$2+1) ".0"; \
		else print "v" $$1 "." $$2 "." ($$3+1) }'); \
	git push origin "$$(git rev-parse HEAD):refs/tags/$$NEW" && echo "Tagged $$NEW"
