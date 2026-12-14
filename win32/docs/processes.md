# Environment and processes (`win32.process`)

## Environment variables

```tigr
from win32.process import set_env, get_env, env_has, unset_env

def main() -> None:
    set_env("DEMO_VALUE", "")
    print(env_has("DEMO_VALUE"))          # True
    set_env("DEMO_VALUE", "42")
    print(get_env("DEMO_VALUE"))          # 42
    unset_env("DEMO_VALUE")
    print(env_has("DEMO_VALUE"))          # False

main()
```

`get_env` returns `""` both for an unset and for an empty variable; `env_has` tells them apart. Changes apply to this process and are inherited by children started afterwards.

## Running a program and waiting

```tigr
from win32.process import run

def main() -> None:
    print(run("cmd.exe", ["/c", "exit", "3"], 10000))    # 3

main()
```

`run(program, args, timeout_ms, flags)` returns the exit code, or `-1` after killing the child when the time is up. Output is not captured. The default `flags` is `CREATE_NO_WINDOW`. A start failure raises `OSError`.

## Managing a child

```tigr
from win32.process import Child, spawn, pid_alive, CREATE_NO_WINDOW

def main() -> None:
    child: Child = spawn("cmd.exe", ["/c", "pause"], "", CREATE_NO_WINDOW)
    print(child.pid > 0)
    if not child.wait(200):
        child.kill()
        child.wait(5000)
    print(child.exit_code())
    print(pid_alive(child.pid))
    child.close()

main()
```

`spawn(program, args, directory, flags)` starts a program without a shell. An empty `directory` keeps the current one. Flags: `0`, `CREATE_NEW_CONSOLE`, `DETACHED_PROCESS`, `CREATE_NO_WINDOW`. Handles are not inherited.

| `Child` method | Does |
|---|---|
| `wait(ms)` | `True` when it finished within `ms` (`0` polls) |
| `exit_code()` | `-1` while it runs, else the exit code. A program that exits with `259` (`STILL_ACTIVE`) also reads as `-1`. |
| `kill()` | terminate with exit code `1` |
| `close()` | release the handle; the process keeps running |

## By process id

`process_id()` is this process. `pid_alive(pid)` is `True` while a process with the id runs, including one that may not be opened for lack of rights. `kill_pid(pid)` terminates it and does nothing when it cannot be opened.

The access rights used for these calls are exported as `SYNCHRONIZE`, `PROCESS_TERMINATE` and `PROCESS_QUERY_LIMITED_INFORMATION`.

## Command lines

`quote_arg(arg)` quotes one argument the way the Windows C runtime reads it; `command_line(program, args)` joins them. `spawn` uses both for ordinary programs.

A `.bat` or `.cmd` program runs through the system `cmd.exe`, which reads a command line by other rules. `spawn` and `run` quote its arguments for `cmd` (the rules of Rust's `Command`), so `&`, `|`, `<`, `>` and `%VAR%` in an argument stay text. They raise `OSError` for an argument with a line break or NUL, and for a script path with `"`, `^` or `%`. The file is found before `cmd.exe` starts, so a missing one raises. In v0.1.0 such arguments could run as commands.

This protects the `cmd.exe` line only: a batch file that expands `%1` without care can still run text from it. `command_line` does not apply these rules, and when the program you start is `cmd.exe` itself, do not pass it untrusted text.
