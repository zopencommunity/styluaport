# styluaport

zopen community port of [StyLua](https://github.com/JohnnyMorganz/StyLua) —
an opinionated Lua code formatter written in Rust.

## Building

This port cross-compiles the Rust code on a Linux on Power (LoP) build
machine using IBM's `s390x-ibm-zos` rustc toolchain, then links the final
binary natively on z/OS with clang++.

```
zopen build -vv
```

The flow (driven by `zopen_init` in `buildenv`):
1. Source tarball transferred to the LoP machine (base64, binary-safe)
2. `cargo build --release --target s390x-ibm-zos --bin stylua`
   (final link failure on LoP is expected — the object files are the goal)
3. GOFF objects collected from rlibs (bitcode converted via llc with
   `-relocation-model=pic`), transferred back to z/OS
4. Linked on z/OS into a single `stylua` executable
   (with `rust_alloc_shims.c` + `zos_shims.o`)

## Usage

```
stylua --check src/
stylua src/main.lua
```

