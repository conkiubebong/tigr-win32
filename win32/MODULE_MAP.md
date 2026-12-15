# Module map

## Capabilities

Distribution `tigr_win32` exposes `import win32` (package) and the submodules below.

| Capability | Public API | Verified targets |
| --- | --- | --- |
| Last error and system messages | `win32.errors`: `last_error`, `error_text`, `describe`, `raise_os`, `raised_code`, `ERROR_*` | windows-x64 |
| UTF-16 / UTF-8 helpers | `win32.text`: `wide`, `wide_block`, `from_block`, `utf8_of`, `hex_of` | windows-x64 |
| Files, directories, handles | `win32.file`: `File`, `read_file`, `write_file`, `append_file`, `same_content`, `copy_file`, `rename_over`, `make_dirs`, `remove_tree`, `list_dir`, `write_atomic`, `read_all`, `write_all` | windows-x64 |
| Path text and queries | `win32.path`: `join`, `parent_of`, `with_extension`, `full_path`, `temp_dir`, `module_path` | windows-x64 |
| Environment and processes | `win32.process`: `get_env`, `set_env`, `spawn`, `Child`, `run`, `pid_alive`, `kill_pid` | windows-x64 |
| Time | `win32.clock`: `sleep_ms`, `tick_ms`, `Deadline`, `Stopwatch` | windows-x64 |
| System random | `win32.random`: `random_bytes`, `random_u64` | windows-x64 |
| Standard handles | `win32.console`: `write_stderr`, `write_stdout` | windows-x64 |

## Source ownership

| File | Owns |
| --- | --- |
| `win32/errors.tg` | `GetLastError`, `SetLastError`, `FormatMessageW` and the error code constants |
| `win32/text.tg` | string conversions (no externs) |
| `win32/file.tg` | `CreateFileW`, `ReadFile`, `WriteFile`, `CloseHandle`, `GetFileSizeEx`, `SetFilePointerEx`, `FlushFileBuffers`, `GetFileAttributesW`, `CreateDirectoryW`, `DeleteFileW`, `RemoveDirectoryW`, `CopyFileW`, `MoveFileExW`, `FindFirstFileW`, `FindNextFileW`, `FindClose` |
| `win32/path.tg` | `GetFullPathNameW`, `GetTempPathW`, `GetModuleFileNameW` |
| `win32/process.tg` | `GetEnvironmentVariableW`, `SetEnvironmentVariableW`, `GetCurrentProcessId`, `CreateProcessW`, `SearchPathW`, `GetSystemDirectoryW`, `WaitForSingleObject`, `GetExitCodeProcess`, `TerminateProcess`, `OpenProcess`, `CloseHandle` |
| `win32/clock.tg` | `Sleep`, `GetTickCount64` |
| `win32/random.tg` | `BCryptGenRandom` |
| `win32/console.tg` | `GetStdHandle`, `WriteFile` |

## Other files

| Path | Holds |
| --- | --- |
| `win32/__init__.tg` | the package entry; declares only `VERSION` |
| `win32/docs/` | user documentation, [index](docs/README.md) |
| `tests/test_win32.tg`, `tests/helper.tg`, `tests/run_tests.ps1` | tests, their child process and the runner |
| `tests/benchmarks/bench_file.tg` | file throughput benchmark |

## Dependencies

- No dependencies. Imports between submodules: `file` -> `errors`, `text`, `path`; `process` -> `errors`, `text`, `file`, `path`; `path` -> `text`.