# Text conversions (`win32.text`)

For programs that call the Windows API themselves.

```tigr
import mem
from win32.text import wide_block, from_block, utf8_of, hex_of

def main() -> None:
    block: int = wide_block("hé")
    print(from_block(block, 100))
    mem.free(block)
    print(hex_of(utf8_of("aé")))    # 61c3a9

main()
```

| Function | Gives |
|---|---|
| `wide(text)` | NUL-terminated UTF-16 as `list[u16]`; bind it to a variable before passing it on |
| `wide_block(text)` | the same in a new memory block; release it with `mem.free` |
| `from_block(address, limit)` | text of the UTF-16 units up to a `0` unit or `limit`; bad surrogates become U+FFFD |
| `utf8_of(text)` | UTF-8 bytes as `list[int]`, no terminator |
| `hex_of(data)` | lowercase hexadecimal text of bytes |
