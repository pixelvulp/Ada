# Ada — the Archivist of Better Yesterdays
#
#   make         build ./ada, the native Ada compiler
#   make test    run the full suite (unit, parser, seal, refusals, e2e)
#   make examples compile and run every example
#   make selfhost prove the loop: ./ada compiles ada.vix, byte-identical
#   make clean   remove build artifacts
#
# Bootstrap: the one and only cc step builds the vendored Vixen interpreter;
# everything after that is Ada compiling Ada. Once ./ada exists she rebuilds
# herself — `make` is self-hosted, `make bootstrap` is the cold start.

VIXEN_SRC = vendor/vixen/vixen.c
VIXEN_ROM = vixen_vix.h

all: ada

$(VIXEN_ROM): vendor/vixen/vixen.vix vendor/vixen/stdlib.vix
	sh vendor/vixen/tools/mkrom.sh vendor/vixen/vixen.vix vendor/vixen/stdlib.vix $(VIXEN_ROM)

vixen: $(VIXEN_SRC) $(VIXEN_ROM)
	cc -O2 -Wall -Wextra -std=c11 -I. -DVIXEN_VIX_EMBEDDED -o vixen $(VIXEN_SRC) -lm

ada: vixen ada.vix
	@mkdir -p build
	@if [ -x ./ada ]; then \
		./ada ada.vix build/ada.new && mv build/ada.new ada; \
	else \
		./vixen --native vendor/vixen/compile.vix ada.vix ada; \
	fi

bootstrap: vixen ada.vix
	./vixen --native vendor/vixen/compile.vix ada.vix ada

selfhost: ada
	mkdir -p build
	./ada ada.vix build/ada2
	./build/ada2 ada.vix build/ada3
	cmp build/ada2 build/ada3
	@echo "ada: ada2 == ada3, byte-identical — the Archivist remembers herself"

test: ada
	./vixen --native tests/ada.vix
	@echo "ada: make test passed"

examples: ada
	mkdir -p build
	./ada examples/hello.ada build/hello
	./build/hello | grep -q "hello from ada"
	./ada examples/fib.ada build/fib
	[ "$$(./build/fib)" = "6765" ]
	./ada examples/ledger.ada build/ledger
	./build/ledger | grep -q "ledger total: 6"
	./ada examples/shelf.ada build/shelf
	./build/shelf | grep -q "the seal remembers 3 records, the shelf holds 4"
	./build/shelf | grep -q "yesterday keeps letters where today keeps postcards"
	./build/shelf | grep -qF 'the whole shelf: ["postcards"'
	./ada examples/ffi.ada build/ffi
	./build/ffi | grep -q "c says: 20 + 22 = 42"
	@echo "ada: examples compiled and ran"

clean:
	rm -f vixen ada $(VIXEN_ROM)
	rm -rf build tests/.ada_tmp

.PHONY: all test examples selfhost bootstrap clean
