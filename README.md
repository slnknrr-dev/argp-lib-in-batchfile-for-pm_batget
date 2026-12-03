# argp

Argument parser for banix commands: GNU and Windows option styles, raw argument capture, handlers as labels.

| field | value |
|---|---|
| kind | lib |
| version | 0.1.1 |
| category | lib |
| lib | `argp` |
| license | MIT |

A command declares its options as labels, such as `:arg[-o][--output]`, and starts with `@goto .argp.parse`. argp captures every raw argument without changing it (quotes, `&`, `^`, `%`), matches bundles (`-ab`), `--`, values (`-o x`, `-ox`, `--out x`) and Windows options (`/O:x`, `/?`), and calls the handler label of each option. Positional words end up in `argc`, `argv[n]` and `argk[n]` (word kind).

The local blocks at the end of `argp.cmd` (from `:.argp.parse` on) are copied into every command; the rest is called as a library. Run as a command, `argp file args...` shows how `file` would parse `args`.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install argp
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).
