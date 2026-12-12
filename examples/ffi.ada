# ffi.ada — the Archivist speaks to C.
#
# An `extern` declaration is a promise: this name lives in a C library.
# The moment one is declared, the program leaves the static archive and
# walks with the dynamic loader; a program without externs never does.
#
# Marshalling: an Ada int goes through the C register window as a plain
# integer; a string box hands over its payload pointer; nil becomes NULL.
# A C return comes back boxed as an Ada int. cstr/read_cstr cross the
# boundary with NUL-terminated text; peek8/poke8/peek64/poke64 read and
# write raw memory.

extern fn printf(fmt)
extern fn malloc(n)
extern fn free(p)
extern fn strlen(s)
extern fn getenv(name)

fn main() {
    printf(cstr("c says: %ld + %ld = %ld\n"), 20, 22, 42)
    mut p = malloc(64)
    poke8(p, 72)
    poke8(p + 1, 33)
    poke8(p + 2, 10)
    printf(cstr("wrote into malloc'd memory: %s"), read_cstr(p))
    print("strlen says:", strlen(p))
    free(p)
    let path = getenv(cstr("PATH"))
    if path == 0 {
        print("no PATH — odd")
    } else {
        print("PATH is", strlen(path), "chars long")
    }
    printf(cstr("c was here\n"))
}
