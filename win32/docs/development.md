# Design, testing and origin

## Design

- **Declarations are shared.** Tigr requires every `@extern` symbol of a whole program to have one signature. The kernel32 declarations here are the ones already used by core/adb, core/store, DaomaiUI and `rt/fs.tg` (`FormatMessageW`, `GetLastError`, `Find*`, `Sleep`), so these modules can be combined in one program. The exception is [`DeleteFileW`](troubleshooting.md#conflicting-extern-signature-for-deletefilew).
- **Big transfers use raw memory blocks** (`mem.alloc`, 1 MiB) with `ReadFile` / `WriteFile` on the address, so a 70 MB file is read with 70 reads of 1 MiB, not copied through per-call packed lists.
- **A submodule declares only what it uses.** `import win32` loads nothing; a program that only reads files does not link process or random-number imports.
- **Two error styles.** See [Errors](errors.md). The code-returning layer is what `core/store` used (booleans), the raising layer what `core/update` used (exceptions); both were separate copies before.
- **No hashing here.** Streaming SHA-256 comes from `tigr-sha256` (`sha2.new_sha256()`); the CNG based hashing that `core/update` first carried was dropped.
- Naming follows `windows-sys` and Go's `golang.org/x/sys/windows` for the raw API names (`CreateFileW`, `GetFileAttributesW`, ...) and Rust's `std::fs` / `std::env` for the helpers (`create_dirs`, `rename_over`, `with_extension`).

## Test

From the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 -Compiler daomai.exe
```

It builds `tests/test_win32.tg` and a child-process helper with `daomai build --release` and runs 90 checks (real files, folders, junctions, processes, environment; Unicode names; a 3 MB file; error codes). Two more checks cover symbolic links and are skipped when the account may not create them (no Developer Mode or elevation). Give `-Compiler` the path of your `daomai.exe`; the default in the script is a path on the maintainer's machine.

## Benchmark

`tests/benchmarks/bench_file.tg` measures file throughput; run the built program with a scratch folder as its argument (the folder is deleted and recreated).

```powershell
daomai build tests\benchmarks\bench_file.tg --release --path . -o out\bench_file.exe
out\bench_file.exe out\bench_work
```

Measured on Windows 10 x64 with DaoMai 0.2.4 (native release, 32 MB file): `write_file` 95 MB/s, `read_all` 95 MB/s, `read_file_u8` 93 MB/s, `same_content` 485 MB/s. These are figures from one machine and compiler version.

## Origin

Implemented from the Microsoft Win32 documentation. Names follow the Rust crate `windows-sys` (MIT OR Apache-2.0, https://github.com/microsoft/windows-rs) and Go `golang.org/x/sys/windows` (BSD-3-Clause, https://github.com/golang/sys); no code was copied from either. The consolidated helpers come from the private DaoMai View Phone port (core/update, core/store, core/adb), generic parts only.
