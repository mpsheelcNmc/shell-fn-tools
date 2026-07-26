# shell-fn-tools

A short set of bash functions for the nginx log directory: make a directory and
enter it, step back up the tree, and check whether a log file has grown past a
warning size. Source one file from `.bashrc` and the helpers are available in
every interactive shell.

## Quick start

git clone https://github.com/mpsheelcNmc/shell-fn-tools
cd shell-fn-tools
mkdir -p ~/.config/shell-functions
cp config/defaults.json ~/.config/shell-functions/config.json
printf '\n. %s/shell/functions.sh\n' "$PWD" >> ~/.bashrc
exec bash

## Functions

| Function | Arguments | What it does |
| --- | --- | --- |
| `mkcd` | directory | creates parents with `mkdir -p`, then `cd` |
| `cdup` | levels (default 1) | moves up N parent directories |
| `fsize` | path | prints size in the unit from config |
| `sf_bytes` | path | prints the raw byte count |
| `sf_human` | bytes | converts bytes to KiB/MiB/GiB/TiB |
| `size_over` | path [limit] | true when the file is above the limit |
| `sf_load_config` | [path] | reads JSON config into `SF_*` variables |

## Configuration

`sf_load_config` reads `~/.config/shell-functions/config.json` unless
`SF_CONFIG` points somewhere else.

| Key | Default | Meaning |
| --- | --- | --- |
| `size_unit` | `human` | `human` or `bytes` for `fsize` output |
| `warn_bytes` | `1048576` | default limit for `size_over` |
| `max_depth` | `3` | reserved for directory scans |

## Sample session

$ mkcd /var/log/nginx/archive
$ fsize access.log
12 MiB
$ size_over access.log 10485760 && echo "rotate soon"
rotate soon
$ cdup 2
$ pwd
/var/log

## Exit codes

`0` success, `1` filesystem or missing file error, `2` bad arguments.

## Tests

bash tests/run_tests.sh
