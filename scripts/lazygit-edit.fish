#!/usr/bin/env fish

set -l filename "$argv[1]"
set -l line 0
if test (count $argv) -ge 2
    set line "$argv[2]"
end

if test -z "$filename"
    echo "lazygit-edit: missing filename" >&2
    exit 2
end

if test -z "$NVIM" -o -z "$LG_NVIM_SOURCE_WIN"
    if string match -qr '^[1-9][0-9]*$' -- "$line"
        exec nvim "+$line" -- "$filename"
    end
    exec nvim -- "$filename"
end

if not string match -qr '^[0-9]+$' -- "$LG_NVIM_SOURCE_WIN"
    echo "lazygit-edit: invalid Neovim window" >&2
    exit 2
end
if not string match -qr '^[0-9]+$' -- "$line"
    echo "lazygit-edit: invalid line number" >&2
    exit 2
end

set -l absolute_file (realpath -m -- "$filename")
set -l escaped_file (string replace -a "'" "''" -- "$absolute_file")
set -l expression "luaeval('require(\"owen.lazygit\").edit(_A)', ['$escaped_file', $line, $LG_NVIM_SOURCE_WIN])"
set -l result (nvim --server "$NVIM" --remote-expr "$expression")
if test "$status" -ne 0 -o "$result" != 1
    echo "lazygit-edit: could not open file in Neovim" >&2
    exit 1
end
