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


## Environment configuration

All machine-specific configuration comes from environment variables —
nothing is hardcoded. Copy `lop-env.example` to `lop-env.local`
(gitignored) and fill in your site's values, or export them before
running `zopen build`:

| Variable | Purpose | Default |
|---|---|---|
| `LOP_HOST` | `user@host` of the LoP (Linux on Power) build machine | **none — required** |
| `LOP_CARGO` | cargo matching the cross rustc version (not latest) | **none — required** |
| `LOP_CARGO_HOME_BIN` | dir containing that cargo | **none — required** |
| `LOP_PYTHON` | z/OS python3 for binary-safe transfers | `python3` from PATH |
| `LOP_RUSTC` | IBM s390x-ibm-zos cross rustc | shared GSA install |
| `LOP_LLVM_BIN` | rustcross llvm tools (llvm-ar, llc) | shared GSA install |
| `ZOS_CLANG` / `ZOS_CLANGXX` | z/OS clang for the native link | `clang` / `clang++` from PATH¹ |
| `RUST_TARGET` | Rust target triple | `s390x-ibm-zos` |
| `RUST_OVERLAYS` | LoP crate-overlay directory (rewrites the `@RUST_OVERLAYS@` placeholder in `zos.patch`) | `$HOME/rust_overlays` |

¹ zopen-build resets PATH for the build environment, so an absolute path
in `lop-env.local` is usually needed.

deltaport additionally needs `LIBONIG_A` (zopen oniguruma's `libonig.a`).

See `lop-env.example` for a ready-to-copy template.
