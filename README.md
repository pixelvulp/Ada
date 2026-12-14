# Ada

*the archivist of better yesterdays*

Ada is a programming language with one conviction: **yesterday is not rewritten.**

She is a full stand-alone language — own syntax, own compiler, own repo — built
to replace C for the kind of programs you actually write: tools, scripts,
compilers, everything Vixen can do and more. Her compiler compiles Ada source
straight to **native x86-64 Linux ELF**, and she is **self-hosted**: `./ada`
compiles her own compiler, byte-identical, with no other language in the loop
after the one-time bootstrap. No C in the loop, no runtime, no dependencies —
and when a program must reach the world C built, `extern` speaks the C ABI
natively (see [The C boundary](#the-c-boundary)).

```
$ make
cc -O2 ... -o vixen vendor/vixen/vixen.c -lm     # bootstrap: one cc, once
./ada ada.vix ada                                # Ada compiles Ada
$ ./ada examples/hello.ada hello
ada: archived examples/hello.ada -> hello (9104 bytes)
$ ./hello
hello from ada — the Archivist remembers
```

Ada is **100% compatible with Vixen**: any Vixen program in the compiled core
compiles and runs identically under `./ada program.vix program` — the
Archivist accepts a Vixen record *as it was written*, plain assignment and
all. Ada's own dialect (`.ada`) keeps the law below.

## The charter

1. **Yesterday is not rewritten.** A `let` binding is a fixed record. Once the
   Archivist has filed it, it does not change — not by you, not by accident,
   not for convenience. Reassigning a binding is not a runtime warning; it is
   a *parse error*:

   ```
   ada: line 3: the Archivist does not rewrite yesterday: 'x' is a fixed record (declare it with: let x = ...)
   ```

2. **What the boxes hold may change.** Immutability is about *bindings*, not
   about freezing the world. Contents of boxes are amendable: `list[0] = 99`
   and `box.field = v` are legal on any binding. If a *binding itself* must be
   able to point somewhere new, you declare it mutable up front:

   ```ada
   let box = [1, 2, 3]      # the record is fixed
   box[0] = 99              # the contents may be amended
   mut total = 0            # a ledger, kept open on purpose
   set total += 7           # ...and amended only with `set`
   ```

3. **The Archivist keeps records.** Compile with `--manifest` and every
   artifact gets a sidecar: source path, a seal (hash) of the exact source
   that produced it, the output size, and the keeper's motto — plus a
   `seals:` section remembering every import (and import of imports) that
   went into the build, each with its own hash. Build reproducibly, know
   what you ran.

   ```
   $ ./ada ledger.ada ledger --manifest
   ada: archived ledger.ada -> ledger (9341 bytes)
   ada: manifest ledger.manifest — the Archivist remembers
   ```

4. **The Archivist speaks.** Errors are sentences, not codes: they tell you
   what was refused, why, and what to do instead. `elif` is a keyword. `#`
   and `//` are both comments.

5. **The Archivist honors the past as it was written.** A `.vix` source is a
   Vixen record: plain assignment (`x = e`, `x += e`) compiles exactly as
   Vixen spells it, and every Vixen program in the compiled core runs
   identically under Ada. She does not rewrite yesterday — she *files* it.
   The law of clause 1 applies to Ada's own dialect, the `.ada` record (or
   force it anywhere with `--vixen` for Vixen semantics on any source).

## The language, briefly

```ada
# ledger.ada — the Archivist's ledger
let rates = [2, 3, 5]

fn rate(n) {
    if n < 10 {
        return rates[0]
    } elif n < 100 {
        return rates[1]
    } else {
        return rates[2]
    }
}

fn main() {
    mut total = 0
    for r in rates {
        set total += rate(r * 10)
    }
    print("ledger balances:", total)
}
```

The syntax is Vixen's shape with the Archivist's law:

| Vixen                        | Ada                              |
| ---------------------------- | -------------------------------- |
| `let x = 1` then `x = 2`     | in `.vix`: accepted as written — in `.ada`: refused; use `mut` + `set` |
| `else if`                    | `elif` (both accepted)           |
| `x[0] = v`, `x.f = v`        | same — contents stay amendable   |
| `#` comments                 | `#` and `//` both work           |
| errors from the interpreter  | errors from the Archivist (`ada: line N: ...`) |

```sh
./ada program.vix program    # a Vixen record: 100% compatible
./ada program.ada program    # Ada's own dialect: the law holds
```

Everything else — functions, lists, maps, strings, `for`/`in`, `while`,
`and`/`or`/`not`, `print`, file I/O — is there, compiled to the same
tagged-value ABI Vixen's compiler emits. Ada and Vixen are sibling compilers
over one runtime shape; a value is a value.

**String interpolation.** Inside any string a single `{` weaves an
expression in — desugared to concatenation with `str(...)` at parse time,
before a single instruction is emitted. There is no runtime cost:

```ada
print("total: {total}")          # total: 42
print("m.a is {m.a}, next is {m.a + 1}")
```

The rules are Vixen's own, exactly: the inside is trimmed of surrounding
whitespace, a literal brace is written `\{`, and an unmatched `{`, empty
`{}`, or unparseable inside stays a literal `{` — interpolation never
turns a string into an error. Because the rules match the Vixen
interpreter's, a string weaves the same way whether Ada compiles it or
Vixen runs it.

## Archives

A snapshot of yesterday can be a value. `archive(v)` seals a deep, frozen
copy of a number, string, list or map — the original may change, the
archive keeps what was:

```ada
let shelf = ["letters", "maps"]
let yesterday = archive(shelf)
push(shelf, "coins")            # today moves on
yesterday[0]                    # "letters" — unchanged, all the way down
```

The seal refuses every road back into the past: indexing into it, writing
a field, `push`, `pop` — each is refused at run time with a sentence, not
a crash: *this list/map is an archive — a sealed record of yesterday does
not change.* Reading is untouched: index it, slice it, take its `len`,
iterate it, print it — an archive behaves like the value it remembers.

## The C boundary

Ada replaces C, but she does not wall it off: the whole world already speaks
the C ABI. Declare an `extern` and Ada calls it natively — no wrappers, no
bindings generator, no C in the build:

```ada
# ffi.ada — the Archivist speaks to C
extern fn printf(fmt)
extern fn malloc(n)
extern fn strlen(s)
extern fn getenv(name)
extern "libm.so.6" fn sin(x)    # a soname pins the library

fn main() {
    printf(cstr("c says: %ld + %ld = %ld\n"), 20, 22, 42)
    let p = malloc(64)
    poke8(p, 72)
    printf(cstr("wrote: %s\n"), read_cstr(p))
    printf(cstr("PATH is %ld chars\n"), strlen(getenv(cstr("PATH"))))
}
```

**Marshalling.** Ada's tagged values cross into C's world at the call:

| Ada value                  | arrives in C as            |
| -------------------------- | -------------------------- |
| an integer (`2n+1` tagged) | a plain integer (`n`)      |
| a string or list box       | its payload pointer        |
| `nil`                      | `NULL`                     |
| a C return value           | boxed back as an Ada int   |

**Raw memory.** `cstr(s)` makes a NUL-terminated copy and hands you its
address; `read_cstr(p)` reads a C string back as an Ada string;
`peek8`/`poke8`/`peek64`/`poke64` read and write raw bytes at any address —
malloc'd memory, mmap'd files, hardware buffers.

**Static stays static.** A program without externs compiles exactly as
before — one static ELF, byte-identical to the archives of yesterday. The
first `extern` declaration summons the dynamic loader (`PT_INTERP`); calls
then go through the GOT, five program headers instead of one. The Archivist
does not change a record that was already correct.

**The rules of the boundary:**

- At most **6 arguments** — the C register window. A seventh is refused at
  the declaration, not discovered at the call.
- Scalar returns only: integers and pointers. No floats, no structs across
  the line (yet).
- An `extern` cannot shadow a builtin or an Ada function — the Archivist
  keeps those names.
- A program with externs exits through libc's `exit`, so stdio flushes; a
  static program exits by syscall. Mixing raw `print` with buffered `printf`
  in one program means the C output lands when libc flushes — at exit.

## Building

```sh
make            # builds ./ada — self-hosted: Ada compiles Ada
make test       # full suite: lexer, parser, seals, refusals, e2e, Vixen records
make examples   # compile and run every example
make selfhost   # prove the loop: ada2 and ada3, byte-identical
make bootstrap  # cold start: the one cc step builds the seed compiler
make clean
```

`vendor/vixen/` carries a pinned, verbatim copy of the Vixen interpreter and
compiler used for exactly one step — the cold start, one `cc` command (see
[vendor/vixen/PROVENANCE.md](vendor/vixen/PROVENANCE.md)). From then on Ada
compiles herself: `./ada ada.vix ada` rebuilds the compiler, and `./ada
ada.vix ada2` followed by `./ada2 ada.vix ada3` produces byte-identical
binaries — the Archivist's records agree with themselves. `vendor/` exists
only to wake her the first time; every build after that is Ada's own work.

## Roadmap

- ~~**Self-hosting**~~ — **done.** `./ada ada.vix ada2` works, and `ada2`
  compiles `ada.vix` into a byte-identical `ada3`: the fixpoint holds, C is
  out of the story after the one-time bootstrap.
- ~~**The C boundary**~~ — **done.** `extern` declarations call the C ABI
  natively (dynamic linking through the GOT), with `cstr`/`read_cstr` and
  `peek8`/`poke8`/`peek64`/`poke64` for raw memory. Programs without
  externs stay static and byte-identical.
- ~~**String interpolation**~~ — **done.** `"total: {total}"` desugars to
  concatenation at parse time — zero runtime cost, Vixen's exact rules,
  `\{` for a literal brace.
- ~~**Archives**~~ — **done.** `archive(v)` seals a deep snapshot as a
  first-class value; the seal refuses every write with a sentence, reading
  is untouched.
- ~~**Manifest v1**~~ — **done.** `--manifest` adds a `seals:` section to
  the sidecar: every import that went into the build, each with its own
  hash, transitive imports included.
- ~~**Rendering values as text**~~ — **done.** `str()` of a list, a map or
  nil speaks the interpreter's tongue: `[1, 2]`, `{"k": v}`, `nil`, nested
  values, strings inside containers quoted and escaped (`\n`, `\t`, `\\`,
  `\u00xx`), and a cycle renders as `...` past fifty decks. One convention
  stays compiled-core: a bool renders `1` or `0`, as in every compiled
  program since the seed — the interpreter's `true`/`false` would need a
  new value tag, and the records say no.
- **Floats, bitwise ops, function pointers** — the interpreter speaks
  them; the compiler does not yet.

## Testing

`make test` runs the suite on the vendored interpreter and drives every
end-to-end check through `./ada` — the same binary you will use. The suite
covers the lexer, the parser (including the three refusal cases), the seal
hash, manifest writing (including the v1 seals section), string
interpolation (weaving, trimming, literal fallbacks, escapes), archives
(snapshot isolation and all four seal refusals), Vixen compatibility
(plain assignment honored in `.vix`, the law holding in `.ada`), the C
boundary (extern calls, raw memory, exit codes on both the static and
dynamic roads, declaration-time refusals), and native compile-and-run of
real programs.

## License

MIT — see [LICENSE](LICENSE). Vendored Vixen code keeps its own MIT license
in [vendor/vixen/LICENSE](vendor/vixen/LICENSE).
