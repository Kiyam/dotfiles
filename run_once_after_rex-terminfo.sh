#!/bin/sh
# Install Rex's xterm-rex terminfo entry and ssh guard once per account. Safe to rerun.
PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
command -v rex >/dev/null || exit 0
rex terminfo setup >/dev/null
