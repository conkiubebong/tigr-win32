# tigr-win32

Thin, safe Windows API bindings for Tigr programs: last-error messages, file-backed I/O, directories, processes, environment, timers and system random bytes. Windows only; tested on Windows x64. No dependencies.

## Install

```
daomai install tigr-win32
```

## Quick start

```tigr
from win32.file import read_all
from win32.errors import raised_code

def main() -> None:
    try:
        read_all("C:\\no_such_folder\\missing.bin")
    except OSError as e:
        print(e)
        print(raised_code())    # 3

main()
```

Data is a `list[int]` of bytes (0 to 255).

## Imports

`win32` is a package. Import the submodule you need; `import win32` on its own declares no Windows functions.

| Import | Gives | Page |
|---|---|---|
| `win32.file` | handles, whole-file and ranged I/O, directories, atomic write | [Files and directories](win32/docs/files.md) |
| `win32.path` | path text, full path, temp folder, executable path | [Paths](win32/docs/paths.md) |
| `win32.process` | environment variables, child processes | [Environment and processes](win32/docs/processes.md) |
| `win32.errors` | last error, system messages, `ERROR_*` | [Errors](win32/docs/errors.md) |
| `win32.text` | UTF-16 and byte conversions | [Text conversions](win32/docs/text.md) |
| `win32.clock`, `win32.random`, `win32.console` | sleep and timers, system random bytes, standard handles | [Time, random and console](win32/docs/system.md) |

Read [the warnings](win32/docs/troubleshooting.md) before using `remove_tree` on folders other programs write to, or mixing this module with `fs`.

Full index: [win32/docs/README.md](win32/docs/README.md). Licence: MIT or Apache-2.0.
