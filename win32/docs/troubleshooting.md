# Troubleshooting and warnings

## `remove_tree` and links

`remove_tree` removes a junction, symbolic link or mount point itself and does not touch its target, whether the link is the argument or lies below it. Versions up to 0.1.0 went into junctions and directory links and **deleted the files of the target**; check that your copy has this fix.

Limits: a link in the middle of the path you pass (`link\sub`) is followed, as by every Win32 call. The check and the deletion are separate steps, so another program that replaces a folder with a junction while `remove_tree` runs can still redirect it. Do not remove a tree that an untrusted program can write to at the same time.

## `conflicting @extern signature for DeleteFileW`

Tigr requires every `@extern` symbol of a whole program to have one signature. `win32.file` declares `DeleteFileW` with a `list[u16]`, while the runtime's `fs` module declares it with an `int`. A program that imports `fs`, calls `fs.remove` and also imports `win32.file` fails to build. Use `win32.file.remove_file` instead of `fs.remove`.

## Empty results

These return an empty value instead of an error: `get_env` (also for unset), `full_path`, `temp_dir`, `list_dir`. Use `env_has`, `exists` or `is_dir` when the difference matters.
