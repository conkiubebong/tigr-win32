# Time, random and console

## Time (`win32.clock`)

```tigr
from win32.clock import Deadline, Stopwatch, sleep_ms, unix_seconds

def main() -> None:
    w: Stopwatch = Stopwatch()
    d: Deadline = Deadline(100)
    while not d.expired():
        sleep_ms(10)
    print(w.elapsed_ms())
    print(unix_seconds())

main()
```

| Name | Gives |
|---|---|
| `sleep_ms(ms)` | block the thread; nothing for `0` or less |
| `tick_ms()` | milliseconds since system start (`GetTickCount64`, about 15 ms resolution) |
| `mono_millis()` | high-resolution monotonic clock; only differences mean something |
| `unix_seconds()`, `unix_millis()` | time since 1970-01-01 |
| `Deadline(ms)` | `remaining()`, `expired()`, `sleep_until(step_ms)`; uses the tick clock |
| `Stopwatch()` | `elapsed_ms()`, `reset()`; uses the monotonic clock |

## System random bytes (`win32.random`)

`random_bytes(count)` and `random_u64()` come from `BCryptGenRandom` with the system preferred generator. Use them for keys, salts and tokens; the Tigr `random` built-in is a seeded generator and is not suitable.

```tigr
from win32.random import random_bytes, random_u64
from win32.text import hex_of

def main() -> None:
    print(hex_of(random_bytes(16)))
    print(random_u64())

main()
```

The generator flag is exported as `BCRYPT_USE_SYSTEM_PREFERRED_RNG`. `random_bytes` returns `[]` for `0` or less and raises `OSError` when the generator fails. `random_u64` returns the signed `int` with the same 64 bits, so it can be negative.

## Standard handles (`win32.console`)

```tigr
from win32.console import write_stdout, write_stderr

def main() -> None:
    write_stdout("done\n")
    write_stderr("warning: example\n")

main()
```

`write_stdout` and `write_stderr` write UTF-8 bytes, unbuffered, without adding a newline, and return `False` on failure. `write_handle(which, text)` takes `STD_OUTPUT` or `STD_ERROR`; `STD_INPUT` is exported too.
