# styluaport patches

## zos.patch
Applied to the StyLua v2.7.0 source for z/OS cross-compilation:

1. `Cargo.toml` `[lib] crate-type` — `["cdylib", "rlib"]` → `["rlib"]`.
   The IBM s390x-ibm-zos cross rustc cannot run the host linker on LoP;
   rlib-only lets cargo produce all object files before the (expected)
   final link failure — linking happens on z/OS with clang++.
2. `Cargo.toml` `[patch.crates-io]` — `libc` pointed at the z/OS libc
   overlay (`~/rust_overlays/libc-zos` on the LoP build machine); stock
   libc has no z/OS support.
3. `Cargo.toml` `[profile.release] lto = false` — LTO is impossible:
   the final link is the z/OS binder, not LLVM.

The buildenv runs `cargo update -p libc` on LoP so Cargo.lock re-resolves
libc to the overlay version (0.2.191).

## smoke_test.sh (not a patch)
Smoke test: formats a Lua snippet with `--indent-type Spaces` and compares
byte-for-byte against the expected output (`chtag -r` + `cmp`, so file
tags under the zopen-build environment cannot cause false failures).

## Overlay dependencies (on LoP, ~/rust_overlays/)
- **libc-zos** (v0.2.191) — z/OS libc bindings.
