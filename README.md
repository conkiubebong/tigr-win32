# tigr-win32

Thin, safe Windows API bindings for Tigr programs: last-error messages, file-backed I/O, directories, processes, environment, timers and system random bytes.

## Capabilities

Install with `daomai install tigr-win32`. Import: `win32` (a package; import the submodule you need). No dependencies. Verified targets: Windows x64 (native release build). Windows only.

| Import | Task | Public API |
| --- | --- | --- |
| `win32.errors` | Last error and its message | `last_error`, `clear_last_error`, `error_text(code)`, `describe(code)`, `raise_os`, `raised_code`, `ERROR_*` |
| `win32.text` | UTF-16 and byte text for API calls | `wide`, `wide_block`, `from_block`, `utf8_of`, `hex_of` |
| `win32.file` | Handles, whole-file and ranged I/O, directories, listing, atomic write | `File`, `open_read`, `create`, `open_append`, `read_file`, `read_range_file`, `write_file`, `append_file`, `*_u8` variants, `same_content`, `copy_file`, `rename_over`, `remove_file`, `make_dirs`, `remove_dir`, `remove_tree`, `list_dir`, `write_atomic`, `attributes`, `exists`, `is_dir`, `file_size`, raising wrappers `read_all`, `read_range`, `write_all`, `append_all`, `replace_file`, `create_dirs` |
| `win32.path` | Path text and path queries | `join`, `join_with`, `parent_of`, `file_name`, `with_extension`, `full_path`, `temp_dir`, `module_path` |
| `win32.process` | Environment, child processes | `get_env`, `env_has`, `set_env`, `unset_env`, `quote_arg`, `command_line`, `spawn`, `Child`, `run`, `pid_alive`, `kill_pid`, `process_id` |
| `win32.clock` | Sleeping, timers | `sleep_ms`, `tick_ms`, `unix_seconds`, `unix_millis`, `mono_millis`, `Deadline`, `Stopwatch` |
| `win32.random` | Operating system random bytes | `random_bytes`, `random_u64` |
| `win32.console` | Standard handles | `write_stderr`, `write_stdout`, `write_handle` |

```tigr
from win32.file import write_all, read_all, list_dir
from win32.errors import raised_code
from win32.process import spawn, CREATE_NO_WINDOW

try:
    read_all("C:\\missing.bin")
except OSError as e:
    print(e)                # read C:\missing.bin: The system cannot find the file specified. (os error 2)
    print(raised_code())    # 2
```

Data is `list[int]` (bytes `0..255`); the `*_u8` functions take `list[u8]`.

## Design

- **Two error styles, one source of truth.** Functions such as `write_file` return `0` or the Win32 error code, so best-effort callers (logs, caches) can ignore failures and everyone can branch on the real code. The `read_all` / `write_all` wrappers raise `OSError("<op> <path>: <system message> (os error N)")` and remember the code for `raised_code()`. The first layer is what `core/store` used (booleans), the second what `core/update` used (exceptions); both were separate copies before.
- **Declarations are shared.** Tigr requires every `@extern` symbol of a whole program to have one signature. The kernel32 declarations here are the ones already used by core/adb, core/store, DaomaiUI and `rt/fs.tg` (`FormatMessageW`, `GetLastError`, `Find*`, `Sleep`), so these modules can be combined in one program. Exception: `DeleteFileW` takes a `list[u16]` here and in those modules, while the runtime's `fs` module declares it with an `int`; a program that imports `fs` and calls `fs.remove` together with `win32.file` fails to build with "conflicting @extern signature". Use `win32.file.remove_file` instead of `fs.remove`.
- **Big transfers use raw memory blocks** (`mem.alloc`, 1 MiB) with `ReadFile` / `WriteFile` on the address, so a 70 MB file is read with 70 reads of 1 MiB, not copied through per-call packed lists.
- **A submodule declares only what it uses.** `import win32` loads nothing; a program that only reads files does not link process or random-number imports.
- **No hashing here.** Streaming SHA-256 comes from `tigr-sha256` (`sha2.new_sha256()`); the CNG based hashing that `core/update` first carried was dropped.
- Naming follows `windows-sys` and Go's `golang.org/x/sys/windows` for the raw API names (`CreateFileW`, `GetFileAttributesW`, ...) and Rust's `std::fs` / `std::env` for the helpers (`create_dirs`, `rename_over`, `with_extension`).

## Test

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1
```

Builds `tests/test_win32.tg` and a child-process helper with `daomai build --release` and runs 67 checks (real files, folders, processes, environment; Unicode names; a 3 MB file; error codes). `tests/bench_file.tg` measures throughput.

Measured on Windows 10 x64 with DaoMai 0.2.4 (native release): `write_file` 95 MB/s, `read_all` 95 MB/s, `read_file_u8` 93 MB/s, `same_content` 485 MB/s (32 MB file).

## Origin

Implemented from the Microsoft Win32 documentation. Names follow the Rust crate `windows-sys` (MIT OR Apache-2.0, https://github.com/microsoft/windows-rs) and Go `golang.org/x/sys/windows` (BSD-3-Clause, https://github.com/golang/sys); no code was copied from either. The consolidated helpers come from the private DaoMai View Phone port (core/update, core/store, core/adb), generic parts only.