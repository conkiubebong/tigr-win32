# Paths (`win32.path`)

Both `/` and `\` count as separators.

```tigr
from win32.path import join, join_with, parent_of, file_name, with_extension, full_path, temp_dir, module_path

def main() -> None:
    print(join("a", "b"))                          # a\b
    print(join_with("a", "b", "/"))                # a/b
    print(parent_of("a\\b\\c.txt"))                # a\b
    print(file_name("a/b/c.txt"))                  # c.txt
    print(with_extension("a\\b.json", "tmp"))      # a\b.tmp
    print(with_extension("a\\.hwm", "tmp"))        # a\.hwm.tmp
    print(full_path("C:\\a\\..\\b"))               # C:\b
    print(temp_dir())
    print(module_path())

main()
```

| Function | Result |
|---|---|
| `join(base, name)` | `base\name`, without doubling a separator; `name` when `base` is empty |
| `join_with(base, name, sep)` | the same with another separator |
| `parent_of(path)` | everything before the last separator, `""` when there is none |
| `file_name(path)` | the last component |
| `with_extension(path, ext)` | replaces or adds the extension; an empty `ext` removes it. A leading dot is not an extension. |
| `full_path(path)` | absolute form with `.` and `..` resolved, `""` on failure |
| `temp_dir()` | the temporary folder without a trailing separator |
| `module_path()` | path of the running executable |

`is_sep(ch)` and `last_sep(path)` are the helpers these use. Queries about what is on disk (`exists`, `is_dir`) are in [`win32.file`](files.md).
