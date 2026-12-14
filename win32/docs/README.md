# tigr-win32 documentation

- [Files and directories](files.md): whole files, ranges, handles, folders, atomic replace.
- [Paths](paths.md): joining and splitting path text, full path, temp folder.
- [Environment and processes](processes.md): variables, starting and stopping programs.
- [Errors](errors.md): error codes or `OSError`, system messages.
- [Text conversions](text.md): UTF-16 for API strings, UTF-8 bytes, hex.
- [Time, random and console](system.md): sleeping, timers, system random bytes, standard handles.
- [Troubleshooting and warnings](troubleshooting.md): `remove_tree` and junctions, the `fs` conflict, other limits.
- [Design, testing and origin](development.md): for people who change the module.

Install with `daomai install tigr-win32`, then import a submodule, for example `from win32.file import read_all`.

## Platforms

Windows only. The tests are run on Windows x64 (native release build). Other targets have not been verified.

## Where the code is

The [module map](../MODULE_MAP.md) lists each file, its public names and the Windows functions it declares.
