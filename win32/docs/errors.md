# Errors (`win32.errors`)

Two styles share one source of truth:

- functions such as `write_file` return `0` or the Win32 error code, and the caller branches on the real code;
- wrappers such as `write_all` raise `OSError("<op> <path>: <system message> (os error N)")` and remember `N` for `raised_code()`.

```tigr
from win32.file import write_file, read_all
from win32.errors import ERROR_PATH_NOT_FOUND, describe, raised_code

def main() -> None:
    code: int = write_file("C:\\no_such_folder\\x.bin", [1])
    if code == ERROR_PATH_NOT_FOUND:
        print(describe(code))
    try:
        read_all("C:\\no_such_folder\\x.bin")
    except OSError as e:
        print(e)
        print(raised_code())    # 3

main()
```

| Function | Gives |
|---|---|
| `last_error()` | `GetLastError` of the calling thread |
| `clear_last_error()` | sets it to `0`, for calls that succeed without touching it |
| `error_text(code)` | the system message, `""` when there is none. The language follows Windows. |
| `describe(code)` | `<message> (os error <code>)` |
| `raise_os(what, path, code)` | raise the `OSError` form above |
| `raised_code()` | code of the most recent `OSError` raised this way, `0` when none. It is one value for the whole program. |

`random_bytes` raises `OSError` without setting a code.

## Constants

`ERROR_SUCCESS`, `ERROR_FILE_NOT_FOUND`, `ERROR_PATH_NOT_FOUND`, `ERROR_ACCESS_DENIED`, `ERROR_INVALID_HANDLE`, `ERROR_NOT_ENOUGH_MEMORY`, `ERROR_INVALID_DRIVE`, `ERROR_NOT_SAME_DEVICE`, `ERROR_NO_MORE_FILES`, `ERROR_SHARING_VIOLATION`, `ERROR_LOCK_VIOLATION`, `ERROR_HANDLE_EOF`, `ERROR_FILE_EXISTS`, `ERROR_INVALID_PARAMETER`, `ERROR_BROKEN_PIPE`, `ERROR_INSUFFICIENT_BUFFER`, `ERROR_DIR_NOT_EMPTY`, `ERROR_ALREADY_EXISTS`, `ERROR_ENVVAR_NOT_FOUND`, `WAIT_TIMEOUT`, `ERROR_OPERATION_ABORTED`.
