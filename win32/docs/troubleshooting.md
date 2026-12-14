# Troubleshooting and warnings

## `remove_tree` follows junctions and directory links

`remove_tree` treats a junction or directory symbolic link like an ordinary folder. It goes into it and **deletes the files of the link target**, also when the target is outside the tree being removed. Do not use it on a tree that may contain links, or that another user or program can write to.

## `conflicting @extern signature for DeleteFileW`

Tigr requires every `@extern` symbol of a whole program to have one signature. `win32.file` declares `DeleteFileW` with a `list[u16]`, while the runtime's `fs` module declares it with an `int`. A program that imports `fs`, calls `fs.remove` and also imports `win32.file` fails to build. Use `win32.file.remove_file` instead of `fs.remove`.

## Empty results

These return an empty value instead of an error: `get_env` (also for unset), `full_path`, `temp_dir`, `list_dir`. Use `env_has`, `exists` or `is_dir` when the difference matters.
