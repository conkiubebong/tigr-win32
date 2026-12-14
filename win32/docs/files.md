# Files and directories (`win32.file`)

The module has two layers:

- Functions such as `write_file` return `0` or the Win32 error code, so a best-effort caller (a log, a cache) can ignore failures.
- The wrappers such as `write_all` raise `OSError`. See [Errors](errors.md).

Data is a `list[int]` of bytes; the `*_u8` functions use `list[u8]`.

## Whole files and ranges

```tigr
from win32.file import write_file, append_file, read_all, read_range, file_size, same_content, remove_file
from win32.path import join, temp_dir

def main() -> None:
    path: str = join(temp_dir(), "tigr_win32_demo.bin")
    print(write_file(path, [1, 2, 3, 4]))       # 0
    print(append_file(path, [5]))               # 0
    print(read_all(path))                       # [1, 2, 3, 4, 5]
    print(read_range(path, 1, 2))               # [2, 3]
    print(file_size(path))                      # 5
    print(same_content(path, [1, 2, 3, 4, 5]))  # True
    remove_file(path)

main()
```

| Returns a code | Raises `OSError` | Does |
|---|---|---|
| `read_file(path, out)`, `read_file_u8(path, out)` | `read_all(path)` | append the whole file to `out` / return it |
| `read_range_file(path, offset, count, out)` | `read_range(path, offset, count)` | bytes from `offset`, fewer at the end |
| `write_file(path, data)`, `write_file_u8(path, data, flush)` | `write_all(path, data)` | create or truncate and write |
| `append_file(path, data)`, `append_file_u8(path, data)` | `append_all(path, data)` | append, creating the file |

`write_file` flushes to disk after writing (the result of the flush is not reported). `write_file_u8` flushes only when `flush` is `True` (default `False`).

`file_size(path)` returns `-1` when the file cannot be opened. `same_content(path, data)` compares in 1 MiB chunks.

## Queries

`exists`, `is_dir` and `is_file` return a `bool`. `attributes(path)` returns the attribute bits, or `INVALID_ATTRIBUTES`; test them with `ATTRIBUTE_DIRECTORY` and `ATTRIBUTE_READONLY`.

## Folders, moving and removing

```tigr
from win32.file import make_dirs, write_file, list_dir, copy_file, rename_over, remove_file, remove_dir
from win32.path import join, temp_dir

def main() -> None:
    root: str = join(temp_dir(), "tigr_win32_folders")
    inner: str = join(root, "inner")
    make_dirs(inner)
    a: str = join(inner, "a.txt")
    b: str = join(inner, "b.txt")
    write_file(a, [65])
    copy_file(a, b)
    rename_over(b, a)
    print(list_dir(inner))      # ['a.txt']
    remove_file(a)
    remove_dir(inner)
    remove_dir(root)

main()
```

| Function | Does |
|---|---|
| `make_dir(path)` | one level; an existing directory is success |
| `make_dirs(path)`, `create_dirs(path)` | the directory and missing parents (code / raise) |
| `list_dir(path)` | names (not paths) without `.` and `..`; `[]` when it cannot be listed |
| `copy_file(source, target)` | copy, overwriting the target |
| `rename_over(source, target)`, `replace_file(source, target)` | move, replacing the target (code / raise) |
| `remove_file(path)`, `remove_dir(path)` | delete a file / an empty directory |
| `remove_tree(path)` | delete everything below `path`, ignoring failures. **Read the [junction warning](troubleshooting.md#remove_tree-follows-junctions-and-directory-links) first.** |

## Atomic replace

`write_atomic(path, data)` (and `write_atomic_u8`) writes a temporary file and renames it over `path`, so a reader sees the old or the new content. It returns `0` or the error code.

The temporary file is `path` with its extension replaced by `tmp` (`state.json` uses `state.tmp`). Two files that differ only in extension therefore share a temporary name; do not write them at the same time.

```tigr
from win32.file import write_atomic, read_all, remove_file
from win32.path import join, temp_dir

def main() -> None:
    path: str = join(temp_dir(), "tigr_win32_state.json")
    print(write_atomic(path, [123, 125]))   # 0
    print(read_all(path))                   # [123, 125]
    remove_file(path)

main()
```

## Handles

`open_read(path)`, `create(path)` (create or truncate) and `open_append(path)` return a `File`. When opening fails, `valid` is `False` and `code` holds the Win32 error.

```tigr
from win32.file import File, create, open_read, remove_file, FILE_END
from win32.path import join, temp_dir

def main() -> None:
    path: str = join(temp_dir(), "tigr_win32_handle.bin")
    out: File = create(path)
    if not out.valid:
        print(out.code)
        return
    out.write([10, 20, 30, 40])
    out.flush()
    out.close()
    f: File = open_read(path)
    print(f.size())                  # 4
    f.seek(-2, FILE_END)
    print(f.read(10))                # [30, 40]
    f.close()
    remove_file(path)

main()
```

Methods: `read(count)`, `write(data)`, `read_block(address, count)`, `write_block(address, count)` (raw memory from `mem.alloc`), `seek(offset, FILE_BEGIN | FILE_CURRENT | FILE_END)`, `size()`, `flush()`, `close()` (safe to call twice).

The module also exports the values it passes to `CreateFileW`: `GENERIC_READ`, `GENERIC_WRITE`, `FILE_APPEND_DATA`, `SHARE_READ`, `SHARE_ALL`, `CREATE_NEW`, `CREATE_ALWAYS`, `OPEN_EXISTING`, `OPEN_ALWAYS`, `INVALID_HANDLE`, and the transfer block size `CHUNK` (1 MiB).

A file opened for reading can be shared with every other user. A file opened by `create` or `open_append` lets others read it but not write it.
