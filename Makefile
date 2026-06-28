# nimcell - build with raylib 6.0
#
# The vendored raylib-nim binding (deps/raylib-nim/) requests a long list of
# dynamic libraries (glfw3, openal, X11, ...) that the upstream binding was
# written for. raylib 6.0+ statically links all of those, so we need only
# -lraylib -lGL -lpthread -lmath. We patch the vendored file here so the
# repo itself doesn't need to ship a modified copy.
#
# Usage:
#   make            # build + run
#   make build      # just build
#   make run        # run the last build
#   make clean      # remove build artifacts
#   make distclean  # remove build artifacts and vendored deps

NIM         ?= nim
ATLAS       ?= atlas
RAYLIB_DIR  ?= /usr/local/lib

RAYLIB_NIM  := deps/raylib-nim/src/raylib.nim
RAYLIB_PASSL := -L$(RAYLIB_DIR) -lraylib -lGL -lpthread -lm

# The exact upstream passL line we want to replace. The line is fixed in the
# vendored commit (see deps/.cache/atlas.active.json) so a literal match is
# fine and keeps the sed portable.
RAYLIB_OLD_PASSL := -lraylib -lglfw3 -lGL -lopenal -lm -lpthread -ldl -lX11 -lXrandr -lXinerama -lXxf86vm -lXcursor

.PHONY: all build run clean distclean patch-raylib

all: build run

# Run `atlas install` if the vendored binding is missing, then mark the
# file as up-to-date so downstream targets see it as built.
$(RAYLIB_NIM): deps/atlas.config
	@test -f $(RAYLIB_NIM) || $(ATLAS) install
	@touch $(RAYLIB_NIM)

# Idempotently patch the vendored raylib.nim to drop the libs that raylib 6.0
# statically links. Safe to run on an already-patched file.
patch-raylib: $(RAYLIB_NIM)
	@if grep -Fqe '$(RAYLIB_OLD_PASSL)' $(RAYLIB_NIM); then \
		sed -i.bak 's|$(RAYLIB_OLD_PASSL)|$(RAYLIB_PASSL)|' $(RAYLIB_NIM) && \
		rm -f $(RAYLIB_NIM).bak && \
		echo "patched $(RAYLIB_NIM)"; \
	else \
		echo "$(RAYLIB_NIM) already patched"; \
	fi

build: patch-raylib
	$(NIM) c -d:release src/main.nim

run: build
	./src/main

clean:
	rm -f src/main
	rm -rf nimcache src/nimcache

distclean: clean
	rm -rf deps/raylib-nim
